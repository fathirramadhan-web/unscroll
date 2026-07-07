package com.unscroll.unscroll

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.text.TextUtils
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.unscroll/native"
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val mc = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        channel = mc

        UnscrollAccessibilityService.onScrollCallback = { pkg, count ->
            runOnUiThread {
                channel?.invokeMethod(
                    "onScrollDetected",
                    mapOf("package" to pkg, "scrollCount" to count)
                )
            }
        }
        UnscrollAccessibilityService.onLimitCallback = { pkg, count ->
            runOnUiThread {
                channel?.invokeMethod(
                    "onLimitReached",
                    mapOf("package" to pkg, "scrollCount" to count)
                )
            }
        }

        mc.setMethodCallHandler { call, result ->
            when (call.method) {
                "isAccessibilityEnabled" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "requestAccessibilityPermission" -> {
                    startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                    result.success(null)
                }
                "isBatteryOptimizationDisabled" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
                    val ok = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && pm != null) {
                        pm.isIgnoringBatteryOptimizations(packageName)
                    } else {
                        true
                    }
                    result.success(ok)
                }
                "requestBatteryOptimization" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                            data = Uri.parse("package:$packageName")
                        }
                        try {
                            startActivity(intent)
                        } catch (_: Exception) {
                            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        }
                    }
                    result.success(null)
                }
                "openAutostartSettings" -> {
                    result.success(openOemAutostartSettings())
                }
                "openPopupPermissionSettings" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:$packageName")
                    }
                    startActivity(intent)
                    result.success(true)
                }
                "isTrackingActive" -> {
                    result.success(NativePrefs.readConfig(this).trackingActive)
                }
                "startTracking" -> {
                    NativePrefs.setTrackingActive(this, true)
                    UnscrollForegroundService.start(this)
                    result.success(null)
                }
                "stopTracking" -> {
                    NativePrefs.setTrackingActive(this, false)
                    OverlayManager.hidePill(this)
                    UnscrollForegroundService.stop(this)
                    result.success(null)
                }
                "setFloatingCounterEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    NativePrefs.setFloatingEnabled(this, enabled)
                    if (!enabled) OverlayManager.hidePill(this)
                    result.success(null)
                }
                "setBlocklist" -> {
                    val list = call.argument<List<String>>("packages") ?: emptyList()
                    NativePrefs.setBlocklist(this, list.toSet())
                    OverlayManager.hidePill(this)
                    result.success(null)
                }
                "setRules" -> {
                    val warnEnabled = call.argument<Boolean>("warnEnabled") ?: true
                    val warnEvery = call.argument<Int>("warnEvery") ?: 100
                    val forceBlockAt = call.argument<Int>("forceBlockAt") ?: 0
                    val languageCode = call.argument<String>("languageCode") ?: "en"
                    NativePrefs.setRules(this, warnEnabled, warnEvery, forceBlockAt, languageCode)
                    result.success(null)
                }
                "clearSnooze" -> {
                    NativePrefs.setSnoozedToday(this, false)
                    result.success(null)
                }
                "snoozeToday" -> {
                    NativePrefs.setSnoozedToday(this, true)
                    result.success(null)
                }
                "getTodayStats" -> {
                    result.success(NativePrefs.getTodayStatsMap(this))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expected = ComponentName(this, UnscrollAccessibilityService::class.java).flattenToString()
        val enabled = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabled)
        while (splitter.hasNext()) {
            if (splitter.next().equals(expected, ignoreCase = true)) {
                return true
            }
        }
        return false
    }

    private fun openOemAutostartSettings(): Boolean {
        val intents = listOf(
            Intent().setComponent(ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity")),
            Intent().setComponent(ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity")),
            Intent().setComponent(ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity")),
            Intent().setComponent(ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity")),
            Intent().setComponent(ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity")),
            Intent().setComponent(ComponentName("com.asus.mobilemanager", "com.asus.mobilemanager.autostart.AutoStartActivity"))
        )
        for (intent in intents) {
            try {
                if (packageManager.resolveActivity(intent, 0) != null) {
                    startActivity(intent)
                    return true
                }
            } catch (_: Exception) {
            }
        }
        val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:$packageName")
        }
        startActivity(fallback)
        return false
    }

    override fun onResume() {
        super.onResume()
        OverlayManager.hidePill(this)
        OverlayManager.dismissBreakOverlay(this)
    }

    override fun onDestroy() {
        UnscrollAccessibilityService.onScrollCallback = null
        UnscrollAccessibilityService.onLimitCallback = null
        super.onDestroy()
    }
}
