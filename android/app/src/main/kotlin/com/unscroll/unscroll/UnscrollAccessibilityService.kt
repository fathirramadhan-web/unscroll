package com.unscroll.unscroll

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.view.accessibility.AccessibilityWindowInfo
import java.util.ArrayDeque

class UnscrollAccessibilityService : AccessibilityService() {

    companion object {
        private const val SCAN_DEBOUNCE_MS = 140L
        private const val MAX_SCAN_WAIT_MS = 240L
        private const val SETTLE_RESCAN_DELAY_MS = 380L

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
    private var pendingSettleScan: Runnable? = null
    private var pendingPackage: String? = null
    private var pendingBatchStartedAt: Long = 0L

    override fun onServiceConnected() {
        super.onServiceConnected()
        isServiceRunning = true
    }

    private fun cancelPendingScans() {
        pendingScan?.let { handler.removeCallbacks(it) }
        pendingSettleScan?.let { handler.removeCallbacks(it) }
        pendingScan = null
        pendingSettleScan = null
        pendingPackage = null
        pendingBatchStartedAt = 0L
    }

    private fun schedulePrimaryScan(pkg: String) {
        pendingScan?.let { handler.removeCallbacks(it) }
        val task = Runnable {
            pendingScan = null
            pendingBatchStartedAt = 0L
            inspectFeed(pkg)
        }
        pendingScan = task
        handler.postDelayed(task, SCAN_DEBOUNCE_MS)
    }

    private fun resolveTargetRoot(pkg: String): AccessibilityNodeInfo? {
        val active = rootInActiveWindow
        if (active != null && active.packageName?.toString() == pkg) {
            return active
        }
        val winList = try {
            windows
        } catch (_: Exception) {
            null
        } ?: return null
        var fallback: AccessibilityNodeInfo? = null
        for (win in winList) {
            if (win.type != AccessibilityWindowInfo.TYPE_APPLICATION) continue
            val root = win.root ?: continue
            if (root.packageName?.toString() == pkg) {
                if (win.isActive || win.isFocused) return root
                if (fallback == null) fallback = root
            }
        }
        return fallback
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val pkg = event?.packageName?.toString() ?: return
        if (pkg == "com.android.systemui") return
        if (pkg == packageName) {
            if (rootInActiveWindow?.packageName?.toString() == packageName) {
                lastPackage = null
                cancelPendingScans()
                OverlayManager.hidePill(this)
            }
            return
        }

        val config = NativePrefs.readConfig(this)
        if (!config.trackingActive) {
            lastPackage = null
            cancelPendingScans()
            OverlayManager.hidePill(this)
            return
        }

        if (!AppDetector.isSupportedShortVideoPackage(pkg) || !config.blocklist.contains(pkg)) {
            val activePkg = rootInActiveWindow?.packageName?.toString()
            val disabledTargetApp = AppDetector.isSupportedShortVideoPackage(pkg) && !config.blocklist.contains(pkg)
            val leftMonitoredApp = activePkg == null || activePkg == pkg || !config.blocklist.contains(activePkg)
            if (disabledTargetApp || leftMonitoredApp) {
                lastPackage = null
                cancelPendingScans()
                OverlayManager.hidePill(this)
            }
            if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
                OverlayManager.dismissBreakOverlay(this)
            }
            return
        }

        val eventType = event.eventType
        val now = SystemClock.uptimeMillis()
        val isScrollOrWindow = eventType == AccessibilityEvent.TYPE_VIEW_SCROLLED ||
            eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED

        if (pendingPackage != pkg) {
            cancelPendingScans()
            pendingPackage = pkg
            pendingBatchStartedAt = now
        }

        if (isScrollOrWindow) {
            // Confirm after fling settle so late-bound metadata or slow animations aren't missed.
            pendingSettleScan?.let { handler.removeCallbacks(it) }
            val settleTask = Runnable {
                pendingSettleScan = null
                inspectFeed(pkg)
            }
            pendingSettleScan = settleTask
            handler.postDelayed(settleTask, SETTLE_RESCAN_DELAY_MS)

            if (pendingScan == null || (now - pendingBatchStartedAt) < MAX_SCAN_WAIT_MS) {
                schedulePrimaryScan(pkg)
            }
        } else if (pendingScan == null) {
            // Do not reset an already-queued scan on content updates so playback animations cannot starve it.
            pendingBatchStartedAt = now
            schedulePrimaryScan(pkg)
        }
    }

    private fun inspectFeed(pkg: String) {
        val config = NativePrefs.readConfig(this)
        if (!config.trackingActive || !config.blocklist.contains(pkg)) return

        val activePkg = rootInActiveWindow?.packageName?.toString()
        if (activePkg == packageName) return
        val root = resolveTargetRoot(pkg) ?: return
        if (!AppDetector.isInShortVideoFeed(root, pkg)) {
            OverlayManager.hidePill(this)
            return
        }

        lastPackage = pkg
        val hash = AppDetector.computeVideoFingerprint(root, pkg)
        if (hash == null || recentSet.contains(hash)) {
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
        cancelPendingScans()
        OverlayManager.hidePill(this)
        OverlayManager.dismissBreakOverlay(this)
        super.onDestroy()
    }
}
