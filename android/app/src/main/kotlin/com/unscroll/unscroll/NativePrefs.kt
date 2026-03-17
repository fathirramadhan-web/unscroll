package com.unscroll.unscroll

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class NativeConfig(
    val trackingActive: Boolean,
    val blocklist: Set<String>,
    val warnEnabled: Boolean,
    val warnEvery: Int,
    val forceBlockAt: Int,
    val showFloating: Boolean,
    val language: String,
    val snoozedToday: Boolean
)

object NativePrefs {
    private const val PREFS_NAME = "unscroll_native"
    private const val KEY_TRACKING_ACTIVE = "tracking_active"
    private const val KEY_BLOCKLIST = "blocklist"
    private const val KEY_WARN_ENABLED = "warn_enabled"
    private const val KEY_WARN_EVERY = "warn_every"
    private const val KEY_FORCE_BLOCK_AT = "force_block_at"
    private const val KEY_SHOW_FLOATING = "show_floating"
    private const val KEY_LANGUAGE = "language"
    private const val KEY_SNOOZE_DATE = "snooze_date"
    private const val KEY_STATS_DATE = "stats_date"
    private const val KEY_STATS_SCROLLS = "stats_scrolls"
    private const val KEY_STATS_INTERVENTIONS = "stats_interventions"
    private const val KEY_STATS_PER_APP = "stats_per_app"

    fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun todayKey(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    @Synchronized
    fun ensureTodayRollover(prefs: SharedPreferences) {
        val today = todayKey()
        val stored = prefs.getString(KEY_STATS_DATE, null)
        if (stored != today) {
            prefs.edit()
                .putString(KEY_STATS_DATE, today)
                .putInt(KEY_STATS_SCROLLS, 0)
                .putInt(KEY_STATS_INTERVENTIONS, 0)
                .putString(KEY_STATS_PER_APP, "{}")
                .apply()
        }
    }

    @Synchronized
    fun readConfig(context: Context): NativeConfig {
        val p = prefs(context)
        ensureTodayRollover(p)
        val today = todayKey()
        val snoozed = p.getString(KEY_SNOOZE_DATE, null) == today
        return NativeConfig(
            trackingActive = p.getBoolean(KEY_TRACKING_ACTIVE, false),
            blocklist = p.getStringSet(KEY_BLOCKLIST, emptySet()) ?: emptySet(),
            warnEnabled = p.getBoolean(KEY_WARN_ENABLED, true),
            warnEvery = p.getInt(KEY_WARN_EVERY, 100),
            forceBlockAt = p.getInt(KEY_FORCE_BLOCK_AT, 0),
            showFloating = p.getBoolean(KEY_SHOW_FLOATING, true),
            language = p.getString(KEY_LANGUAGE, "en") ?: "en",
            snoozedToday = snoozed
        )
    }

    @Synchronized
    fun recordSwipe(context: Context, appId: String): Int {
        val p = prefs(context)
        ensureTodayRollover(p)
        val total = p.getInt(KEY_STATS_SCROLLS, 0) + 1
        val perAppJson = try {
            JSONObject(p.getString(KEY_STATS_PER_APP, "{}") ?: "{}")
        } catch (_: Exception) {
            JSONObject()
        }
        val prev = perAppJson.optInt(appId, 0)
        perAppJson.put(appId, prev + 1)

        p.edit()
            .putInt(KEY_STATS_SCROLLS, total)
            .putString(KEY_STATS_PER_APP, perAppJson.toString())
            .apply()
        return total
    }

    @Synchronized
    fun recordIntervention(context: Context): Int {
        val p = prefs(context)
        ensureTodayRollover(p)
        val count = p.getInt(KEY_STATS_INTERVENTIONS, 0) + 1
        p.edit().putInt(KEY_STATS_INTERVENTIONS, count).apply()
        return count
    }

    @Synchronized
    fun getTodayStatsMap(context: Context): Map<String, Any> {
        val p = prefs(context)
        ensureTodayRollover(p)
        val perAppJson = try {
            JSONObject(p.getString(KEY_STATS_PER_APP, "{}") ?: "{}")
        } catch (_: Exception) {
            JSONObject()
        }
        val perApp = mutableMapOf<String, Int>()
        val keys = perAppJson.keys()
        while (keys.hasNext()) {
            val k = keys.next()
            perApp[k] = perAppJson.optInt(k, 0)
        }
        return mapOf(
            "scrolls" to p.getInt(KEY_STATS_SCROLLS, 0),
            "interventions" to p.getInt(KEY_STATS_INTERVENTIONS, 0),
            "perApp" to perApp,
            "snoozed" to (p.getString(KEY_SNOOZE_DATE, null) == todayKey())
        )
    }

    fun setTrackingActive(context: Context, active: Boolean) {
        prefs(context).edit().putBoolean(KEY_TRACKING_ACTIVE, active).apply()
    }

    fun setFloatingEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_SHOW_FLOATING, enabled).apply()
    }

    fun setBlocklist(context: Context, packages: Set<String>) {
        prefs(context).edit().putStringSet(KEY_BLOCKLIST, packages).apply()
    }

    fun setRules(
        context: Context,
        warnEnabled: Boolean,
        warnEvery: Int,
        forceBlockAt: Int,
        language: String
    ) {
        prefs(context).edit()
            .putBoolean(KEY_WARN_ENABLED, warnEnabled)
            .putInt(KEY_WARN_EVERY, warnEvery)
            .putInt(KEY_FORCE_BLOCK_AT, forceBlockAt)
            .putString(KEY_LANGUAGE, language)
            .apply()
    }

    fun setSnoozedToday(context: Context, snooze: Boolean) {
        prefs(context).edit()
            .putString(KEY_SNOOZE_DATE, if (snooze) todayKey() else null)
            .apply()
    }
}
