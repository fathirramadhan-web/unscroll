package com.unscroll.unscroll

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
            packageName == "com.zhiliaoapp.musically" || packageName == "com.ss.android.ugc.trill" -> true
            packageName == "com.facebook.katana" -> containsViewIdSubstring(root, "fb_shorts") || containsViewIdSubstring(root, "reel")
            packageName == "com.twitter.android" -> containsViewIdSubstring(root, "video") || containsViewIdSubstring(root, "immersive")
            else -> false
        }
    }

    private fun hasAnyVisibleViewId(root: AccessibilityNodeInfo, viewIds: List<String>): Boolean {
        for (id in viewIds) {
            try {
                val nodes = root.findAccessibilityNodeInfosByViewId(id)
                if (!nodes.isNullOrEmpty()) {
                    for (node in nodes) {
                        if (node.isVisibleToUser) return true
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

    private fun traversePreOrder(
        root: AccessibilityNodeInfo?,
        maxDepth: Int = MAX_TRAVERSAL_DEPTH,
        maxNodes: Int = MAX_VISITED_NODES,
        visitor: (AccessibilityNodeInfo) -> Boolean
    ) {
        if (root == null) return
        val stack = ArrayDeque<Pair<AccessibilityNodeInfo, Int>>()
        stack.addLast(root to 0)
        var visited = 0
        while (stack.isNotEmpty() && visited < maxNodes) {
            val (node, depth) = stack.removeLast()
            visited += 1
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

    fun computeVideoFingerprint(root: AccessibilityNodeInfo?, packageName: String): String {
        val parts = mutableListOf(packageName)
        collectFingerprintTokens(root, parts)
        val joined = parts.joinToString("|")
        val digest = MessageDigest.getInstance("SHA-256").digest(joined.toByteArray())
        return digest.take(8).joinToString("") { "%02x".format(it) }
    }

    private fun collectFingerprintTokens(
        root: AccessibilityNodeInfo?,
        out: MutableList<String>
    ) {
        traversePreOrder(root) { node ->
            if (out.size >= MAX_FINGERPRINT_TOKENS) return@traversePreOrder false
            val text = node.text?.toString()?.trim()
            if (!text.isNullOrEmpty() && text.length in 2..80 && node.isVisibleToUser) {
                out.add(text)
            } else {
                val desc = node.contentDescription?.toString()?.trim()
                if (!desc.isNullOrEmpty() && desc.length in 2..80 && node.isVisibleToUser) {
                    out.add(desc)
                }
            }
            out.size < MAX_FINGERPRINT_TOKENS
        }
    }
}
