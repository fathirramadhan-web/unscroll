import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/social_apps.dart';
import '../models/app_rule.dart';
import '../models/scroll_stat.dart';

class AppRepository {
  static const _keyLanguage = 'unscroll_language_code';
  static const _keyOnboardingDone = 'unscroll_onboarding_done';
  static const _keyAppRules = 'unscroll_app_rules';
  static const _keyWarnEnabled = 'unscroll_warn_enabled';
  static const _keyWarnEvery = 'unscroll_warn_every';
  static const _keyForceBlockAt = 'unscroll_force_block_at';
  static const _keyFloatingCounter = 'unscroll_floating_counter';
  static const _keyStatsToday = 'unscroll_stats_today';
  static const _keyLastDate = 'unscroll_last_date';
  static const _keyAutostartSelfChecked = 'unscroll_autostart_checked';
  static const _keyPopupSelfChecked = 'unscroll_popup_checked';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> getLanguageCode() async => (await _prefs).getString(_keyLanguage);

  Future<void> setLanguageCode(String code) async =>
      (await _prefs).setString(_keyLanguage, code);

  Future<bool> isOnboardingDone() async =>
      (await _prefs).getBool(_keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool done) async =>
      (await _prefs).setBool(_keyOnboardingDone, done);

  Future<List<AppRule>> getAppRules() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyAppRules);
    if (raw == null || raw.isEmpty) {
      return SocialApps.all
          .map(
            (a) => AppRule(
              appId: a.id,
              packageName: a.primaryPackage,
              displayName: a.name,
              enabled: true,
            ),
          )
          .toList();
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => AppRule.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAppRules(List<AppRule> rules) async {
    final prefs = await _prefs;
    await prefs.setString(
      _keyAppRules,
      jsonEncode(rules.map((r) => r.toJson()).toList()),
    );
  }

  Future<bool> isWarnEnabled() async =>
      (await _prefs).getBool(_keyWarnEnabled) ?? true;

  Future<void> setWarnEnabled(bool value) async =>
      (await _prefs).setBool(_keyWarnEnabled, value);

  Future<int> getWarnEvery() async =>
      (await _prefs).getInt(_keyWarnEvery) ?? 100;

  Future<void> setWarnEvery(int value) async =>
      (await _prefs).setInt(_keyWarnEvery, value);

  Future<int> getForceBlockAt() async =>
      (await _prefs).getInt(_keyForceBlockAt) ?? 0;

  Future<void> setForceBlockAt(int value) async =>
      (await _prefs).setInt(_keyForceBlockAt, value);

  Future<bool> isFloatingCounterEnabled() async =>
      (await _prefs).getBool(_keyFloatingCounter) ?? true;

  Future<void> setFloatingCounterEnabled(bool value) async =>
      (await _prefs).setBool(_keyFloatingCounter, value);

  Future<bool> isAutostartChecked() async =>
      (await _prefs).getBool(_keyAutostartSelfChecked) ?? false;

  Future<void> setAutostartChecked(bool value) async =>
      (await _prefs).setBool(_keyAutostartSelfChecked, value);

  Future<bool> isPopupChecked() async =>
      (await _prefs).getBool(_keyPopupSelfChecked) ?? false;

  Future<void> setPopupChecked(bool value) async =>
      (await _prefs).setBool(_keyPopupSelfChecked, value);

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<ScrollStat> getTodayStats() async {
    final prefs = await _prefs;
    final today = _todayKey();
    final lastDate = prefs.getString(_keyLastDate);
    if (lastDate != today) {
      await prefs.setString(_keyLastDate, today);
      final empty = ScrollStat.empty(dateKey: today);
      await saveTodayStats(empty);
      return empty;
    }
    final raw = prefs.getString(_keyStatsToday);
    if (raw == null || raw.isEmpty) {
      return ScrollStat.empty(dateKey: today);
    }
    return ScrollStat.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveTodayStats(ScrollStat stat) async {
    final prefs = await _prefs;
    await prefs.setString(_keyLastDate, _todayKey());
    await prefs.setString(_keyStatsToday, jsonEncode(stat.toJson()));
  }
}
