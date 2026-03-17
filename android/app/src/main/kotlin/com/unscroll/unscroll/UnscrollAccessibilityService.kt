package com.unscroll.unscroll

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.view.accessibility.AccessibilityEvent
import java.util.ArrayDeque

class UnscrollAccessibilityService : AccessibilityService() {

    companion object {
        @Volatile
        var onScrollCallback: ((String, Int) -> Unit)? = null

        @Volatile
        var onLimitCallback: ((String, Int) -> Unit)? = null

        @Volatile
        var isServiceRunning: Boolean = false
    }

    private val handler = Handler(Looper.getMainLooper())
    private val recentHashes = ArrayDeque<String>()
    private val recentSet = HashSet<String>()
    private var sessionSwipes = 0
    private var lastPackage: String? = null
    private var pendingScan: Runnable? = null

    override fun onServiceConnected() {
        super.onServiceConnected()
        isServiceRunning = true
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val pkg = event?.packageName?.toString() ?: return
        if (pkg == packageName || pkg == "com.android.systemui") return

        val config = NativePrefs.readConfig(this)
        if (!config.trackingActive) {
            OverlayManager.hidePill(this)
            return
        }

        if (!AppDetector.isSupportedShortVideoPackage(pkg) || !config.blocklist.contains(pkg)) {
            if (lastPackage != null && lastPackage != pkg) {
                lastPackage = null
                OverlayManager.hidePill(this)
            }
            return
        }

        pendingScan?.let { handler.removeCallbacks(it) }
        val task = Runnable { inspectFeed(pkg) }
        pendingScan = task
        handler.postDelayed(task, 140L)
    }

    private fun inspectFeed(pkg: String) {
        val config = NativePrefs.readConfig(this)
        if (!config.trackingActive) return

        val root = rootInActiveWindow
        if (!AppDetector.isInShortVideoFeed(root, pkg)) {
            OverlayManager.hidePill(this)
            return
        }

        lastPackage = pkg
        val hash = AppDetector.computeVideoFingerprint(root, pkg)
        if (recentSet.contains(hash)) {
            if (config.showFloating) {
                val total = NativePrefs.getTodayStatsMap(this)["scrolls"] as? Int ?: 0
                OverlayManager.showOrUpdatePill(this, total, config.language)
            }
            return
        }

        recentHashes.addLast(hash)
        recentSet.add(hash)
        while (recentHashes.size > 40) {
            val oldest = recentHashes.removeFirst()
            recentSet.remove(oldest)
        }

        val appId = AppDetector.canonicalAppId(pkg)
        val todayTotal = NativePrefs.recordSwipe(this, appId)
        sessionSwipes += 1

        if (config.showFloating) {
            OverlayManager.showOrUpdatePill(this, todayTotal, config.language)
        }
        onScrollCallback?.invoke(pkg, todayTotal)

        if (config.snoozedToday) return

        if (config.forceBlockAt > 0 && todayTotal >= config.forceBlockAt) {
            NativePrefs.recordIntervention(this)
            onLimitCallback?.invoke(pkg, todayTotal)
            OverlayManager.showBreakOverlay(
                context = this,
                count = todayTotal,
                limit = config.forceBlockAt,
                mode = OverlayActionMode.BLOCK,
                language = config.language,
                onStopHere = { goHome() },
                onKeepGoing = {},
                onSnooze = { NativePrefs.setSnoozedToday(this, true) }
            )
            return
        }

        if (config.warnEnabled && config.warnEvery > 0 && sessionSwipes >= config.warnEvery) {
            sessionSwipes = 0
            NativePrefs.recordIntervention(this)
            onLimitCallback?.invoke(pkg, todayTotal)
            OverlayManager.showBreakOverlay(
                context = this,
                count = todayTotal,
                limit = config.warnEvery,
                mode = OverlayActionMode.CHECK_IN,
                language = config.language,
                onStopHere = { goHome() },
                onKeepGoing = {},
                onSnooze = { NativePrefs.setSnoozedToday(this, true) }
            )
        }
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(home)
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        isServiceRunning = false
        OverlayManager.hidePill(this)
        OverlayManager.dismissBreakOverlay(this)
        super.onDestroy()
    }
}
