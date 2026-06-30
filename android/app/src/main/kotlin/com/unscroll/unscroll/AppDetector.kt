package com.unscroll.unscroll

import android.graphics.Rect
import android.view.accessibility.AccessibilityNodeInfo
import java.security.MessageDigest

object AppDetector {
    private val instagramReelIds = listOf(
        "com.instagram.android:id/clips_viewer_view_pager",
        "com.instagram.android:id/clips_video_container",
        "com.instagram.android:id/clips_swipe_refresh_container",
        "com.instagram.android:id/clips_item_container",
        "com.instagram.android:id/clips_root_container",
        "com.instagram.android:id/clips_gesture_view"
    )

    private val youtubeShortIds = listOf(
        "com.google.android.youtube:id/reel_player_page_container",
        "com.google.android.youtube:id/reel_player_page_content",
        "com.google.android.youtube:id/reel_player_page_view",
        "com.google.android.youtube:id/reel_watch_fragment",
        "com.google.android.youtube:id/shorts_player"
    )

    private val tiktokFeedIdSuffixes = listOf(
        "view_rootview",
        "player_view",
        "long_press_layout",
        "video_container_area",
        "player_view_pager"
    )

    fun canonicalAppId(packageName: String): String = when {
        packageName == "com.instagram.android" -> "instagram"
        packageName == "com.zhiliaoapp.musically" || packageName == "com.ss.android.ugc.trill" -> "tiktok"
        packageName.endsWith(".android.youtube") -> "youtube"
        packageName == "com.twitter.android" -> "x"
        packageName == "com.facebook.katana" -> "facebook"
        else -> packageName
    }

    fun isSupportedShortVideoPackage(packageName: String): Boolean =
        packageName == "com.instagram.android" ||
            packageName == "com.zhiliaoapp.musically" ||
            packageName == "com.ss.android.ugc.trill" ||
            packageName.endsWith(".android.youtube") ||
            packageName == "com.twitter.android" ||
            packageName == "com.facebook.katana"

    fun isInShortVideoFeed(root: AccessibilityNodeInfo?, packageName: String): Boolean {
        if (root == null) return false
        return when {
            packageName == "com.instagram.android" -> hasAnyVisibleViewId(root, instagramReelIds)
            packageName.endsWith(".android.youtube") -> {
                val basePkg = packageName
                val customIds = youtubeShortIds.map { it.replace("com.google.android.youtube", basePkg) }
                hasAnyVisibleViewId(root, customIds)
            }
            isTikTokPackage(packageName) -> {
                val customIds = tiktokFeedIdSuffixes.map { "$packageName:id/$it" }
                hasAnyVisibleViewId(root, customIds)
            }
            packageName == "com.facebook.katana" -> containsViewIdSubstring(root, "fb_shorts") || containsViewIdSubstring(root, "reel")
            packageName == "com.twitter.android" -> containsViewIdSubstring(root, "video") || containsViewIdSubstring(root, "immersive")
            else -> false
        }
    }

    private fun hasAnyVisibleViewId(root: AccessibilityNodeInfo, viewIds: List<String>): Boolean {
        val rect = Rect()
        for (id in viewIds) {
            try {
                val nodes = root.findAccessibilityNodeInfosByViewId(id)
                if (!nodes.isNullOrEmpty()) {
                    for (node in nodes) {
                        if (!node.isVisibleToUser) continue
                        node.getBoundsInScreen(rect)
                        if (rect.width() > 0 && rect.height() > 0) return true
                    }
                }
            } catch (_: Exception) {
            }
        }
        return false
    }

    private const val MAX_TRAVERSAL_DEPTH = 48
    private const val MAX_VISITED_NODES = 400
    private const val MAX_FINGERPRINT_TOKENS = 14

    // Volatile playback timers and persistent navigation bars shared across TikTok videos.
    private val ignoredFingerprintViewIds = setOf(
        "video_seek_bar",
        "video_seek_duration",
        "video_seek_duration_mask",
        "total_video_time",
        "vyn",
        "fwg",
        "fwf",
        "osm",
        "v3t",
        "zv6"
    )

    private fun viewIdSuffix(node: AccessibilityNodeInfo): String {
        val raw = node.viewIdResourceName ?: return ""
        val slash = raw.lastIndexOf('/')
        return (if (slash >= 0) raw.substring(slash + 1) else raw).lowercase()
    }

    private fun isTikTokPackage(packageName: String): Boolean =
        packageName == "com.zhiliaoapp.musically" || packageName == "com.ss.android.ugc.trill"

    private fun findActiveTikTokFeedNode(
        root: AccessibilityNodeInfo,
        packageName: String
    ): AccessibilityNodeInfo? {
        val candidates = try {
            root.findAccessibilityNodeInfosByViewId("$packageName:id/view_rootview")
        } catch (_: Exception) {
            null
        }
        if (candidates.isNullOrEmpty()) return null
        val rect = Rect()
        var best: AccessibilityNodeInfo? = null
        var bestArea = 0L
        for (node in candidates) {
            if (!node.isVisibleToUser) continue
            node.getBoundsInScreen(rect)
            val w = rect.width().coerceAtLeast(0).toLong()
            val h = rect.height().coerceAtLeast(0).toLong()
            val area = w * h
            if (area > bestArea) {
                bestArea = area
                best = node
            }
        }
        return best
    }

    private fun traversePreOrder(
        root: AccessibilityNodeInfo?,
        maxDepth: Int = MAX_TRAVERSAL_DEPTH,
        maxNodes: Int = MAX_VISITED_NODES,
        skipSubtreeIds: Set<String> = emptySet(),
        visitor: (AccessibilityNodeInfo) -> Boolean
    ) {
        if (root == null) return
        val stack = ArrayDeque<Pair<AccessibilityNodeInfo, Int>>()
        stack.addLast(root to 0)
        var visited = 0
        while (stack.isNotEmpty() && visited < maxNodes) {
            val (node, depth) = stack.removeLast()
            visited += 1
            if (skipSubtreeIds.isNotEmpty() && viewIdSuffix(node) in skipSubtreeIds) {
                continue
            }
            if (!visitor(node)) return
            if (depth >= maxDepth) continue
            for (i in node.childCount - 1 downTo 0) {
                node.getChild(i)?.let { stack.addLast(it to depth + 1) }
            }
        }
    }

    private fun containsViewIdSubstring(node: AccessibilityNodeInfo?, needle: String): Boolean {
        var found = false
        traversePreOrder(node) { current ->
            val id = current.viewIdResourceName?.lowercase() ?: ""
            if (id.contains(needle) && current.isVisibleToUser) {
                found = true
                false
            } else {
                true
            }
        }
        return found
    }

    fun computeVideoFingerprint(root: AccessibilityNodeInfo?, packageName: String): String? {
        if (root == null) return null
        val parts = mutableListOf(packageName)
        val scopedRoot = if (isTikTokPackage(packageName)) {
            findActiveTikTokFeedNode(root, packageName) ?: root
        } else {
            root
        }
        collectFingerprintTokens(scopedRoot, parts)
        if (parts.size <= 1 && scopedRoot !== root) {
            collectFingerprintTokens(root, parts)
        }
        if (parts.size <= 1) return null
        val joined = parts.joinToString("|")
        val digest = MessageDigest.getInstance("SHA-256").digest(joined.toByteArray())
        return digest.take(8).joinToString("") { "%02x".format(it) }
    }

    private fun collectFingerprintTokens(
        root: AccessibilityNodeInfo?,
        out: MutableList<String>
    ) {
        traversePreOrder(root, skipSubtreeIds = ignoredFingerprintViewIds) { node ->
            if (out.size >= MAX_FINGERPRINT_TOKENS) return@traversePreOrder false
            if (!node.isVisibleToUser) return@traversePreOrder true
            val suffix = viewIdSuffix(node)
            val minLen = if (suffix == "title" || suffix == "desc") 1 else 2
            val text = node.text?.toString()?.trim()
            if (!text.isNullOrEmpty() && text.length in minLen..80) {
                out.add(text)
            } else {
                val desc = node.contentDescription?.toString()?.trim()
                if (!desc.isNullOrEmpty() && desc.length in minLen..80) {
                    out.add(desc)
                }
            }
            out.size < MAX_FINGERPRINT_TOKENS
        }
    }
}
