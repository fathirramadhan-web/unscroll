package com.unscroll.unscroll

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class RestartReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            val config = NativePrefs.readConfig(context)
            if (config.trackingActive) {
                UnscrollForegroundService.start(context)
            }
        }
    }
}
