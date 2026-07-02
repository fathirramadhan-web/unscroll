import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/social_apps.dart';
import '../../core/localization/locale_provider.dart';
import '../../data/models/app_rule.dart';
import '../../data/models/scroll_stat.dart';
import '../../data/repositories/app_repository.dart';
import '../../services/native_bridge.dart';
import '../../services/rust_engine.dart';

class AppState {
  const AppState({
    required this.initialized,
    required this.onboardingDone,
    required this.accessibilityGranted,
    required this.batteryExempted,
    required this.autostartDone,
    required this.popupDone,
    required this.trackingActive,
    required this.floatingCounterEnabled,
    required this.warnEnabled,
    required this.warnEvery,
    required this.forceBlockAt,
    required this.rules,
    required this.stat,
    required this.eval,
    required this.rustNativeActive,
  });

  factory AppState.initial() => AppState(
        initialized: false,
        onboardingDone: false,
        accessibilityGranted: false,
        batteryExempted: false,
        autostartDone: false,
        popupDone: false,
        trackingActive: false,
        floatingCounterEnabled: true,
        warnEnabled: true,
        warnEvery: 100,
        forceBlockAt: 0,
        rules: SocialApps.all
            .map(
              (a) => AppRule(
                appId: a.id,
                packageName: a.primaryPackage,
                displayName: a.name,
                enabled: true,
              ),
            )
            .toList(),
        stat: const ScrollStat.empty(),
        eval: RustEngine.instance.evaluate(
          todaySwipes: 0,
          sessionSwipes: 0,
          breaksToday: 0,
          warnEvery: 100,
          warnEnabled: true,
          forceBlockAt: 0,
          snoozed: false,
        ),
        rustNativeActive: RustEngine.instance.isNativeLoaded,
      );

  final bool initialized;
  final bool onboardingDone;
  final bool accessibilityGranted;
  final bool batteryExempted;
  final bool autostartDone;
  final bool popupDone;
  final bool trackingActive;
  final bool floatingCounterEnabled;
  final bool warnEnabled;
  final int warnEvery;
  final int forceBlockAt;
  final List<AppRule> rules;
  final ScrollStat stat;
  final UnscrollEvalSnapshot eval;
  final bool rustNativeActive;

  bool get allPermissionsReady => accessibilityGranted && batteryExempted;

  AppState copyWith({
    bool? initialized,
    bool? onboardingDone,
    bool? accessibilityGranted,
    bool? batteryExempted,
    bool? autostartDone,
    bool? popupDone,
    bool? trackingActive,
    bool? floatingCounterEnabled,
    bool? warnEnabled,
    int? warnEvery,
    int? forceBlockAt,
    List<AppRule>? rules,
    ScrollStat? stat,
    UnscrollEvalSnapshot? eval,
    bool? rustNativeActive,
  }) {
    return AppState(
      initialized: initialized ?? this.initialized,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      accessibilityGranted: accessibilityGranted ?? this.accessibilityGranted,
      batteryExempted: batteryExempted ?? this.batteryExempted,
      autostartDone: autostartDone ?? this.autostartDone,
      popupDone: popupDone ?? this.popupDone,
      trackingActive: trackingActive ?? this.trackingActive,
      floatingCounterEnabled:
          floatingCounterEnabled ?? this.floatingCounterEnabled,
      warnEnabled: warnEnabled ?? this.warnEnabled,
      warnEvery: warnEvery ?? this.warnEvery,
      forceBlockAt: forceBlockAt ?? this.forceBlockAt,
      rules: rules ?? this.rules,
      stat: stat ?? this.stat,
      eval: eval ?? this.eval,
      rustNativeActive: rustNativeActive ?? this.rustNativeActive,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(this._repo, this._native, this._rust, this._languageCode)
      : super(AppState.initial()) {
    _init();
  }

  final AppRepository _repo;
  final NativeBridge _native;
  final RustEngine _rust;
  String _languageCode;
  StreamSubscription<NativeScrollEvent>? _sub;

  Future<void> _init() async {
    _native.ensureInitialized();
    _sub = _native.events.listen((_) => refreshFromNative());

    final onboardingDone = await _repo.isOnboardingDone();
    final rules = await _repo.getAppRules();
    final warnEnabled = await _repo.isWarnEnabled();
    final warnEvery = await _repo.getWarnEvery();
    final forceBlockAt = await _repo.getForceBlockAt();
    final floatingCounter = await _repo.isFloatingCounterEnabled();
    final autostartDone = await _repo.isAutostartChecked();
    final popupDone = await _repo.isPopupChecked();
    var stat = await _repo.getTodayStats();

    final a11y = await _native.isAccessibilityEnabled();
    final battery = await _native.isBatteryOptimizationDisabled();
    final tracking = await _native.isTrackingActive();

    final nativeStats = await _native.getTodayStats();
    if (nativeStats != null) {
      stat = _mergeNativeStats(stat, nativeStats);
    }

    final eval = _evaluate(stat, warnEvery, warnEnabled, forceBlockAt);
    state = state.copyWith(
      initialized: true,
      onboardingDone: onboardingDone,
      accessibilityGranted: a11y,
      batteryExempted: battery,
      autostartDone: autostartDone,
      popupDone: popupDone,
      trackingActive: tracking && a11y,
      floatingCounterEnabled: floatingCounter,
      warnEnabled: warnEnabled,
      warnEvery: warnEvery,
      forceBlockAt: forceBlockAt,
      rules: rules,
      stat: stat.copyWith(savedMinutes: eval.savedMinutes),
      eval: eval,
    );

    await _syncNativeConfig();
  }

  ScrollStat _mergeNativeStats(ScrollStat current, Map<String, dynamic> raw) {
    final scrolls = (raw['scrolls'] as num?)?.toInt() ?? current.todayScrollCount;
    final breaks = (raw['interventions'] as num?)?.toInt() ?? current.breaksToday;
    final snoozed = raw['snoozed'] as bool? ?? current.snoozedToday;
    final perAppRaw = (raw['perApp'] as Map?)?.cast<String, dynamic>();
    final perApp = perAppRaw != null
        ? perAppRaw.map((k, v) => MapEntry(k, (v as num).toInt()))
        : Map<String, int>.from(current.perAppScrolls);
    return current.copyWith(
      todayScrollCount: scrolls,
      sessionScrollCount: scrolls == 0 ? 0 : current.sessionScrollCount,
      breaksToday: breaks,
      snoozedToday: snoozed,
      perAppScrolls: perApp,
    );
  }

  UnscrollEvalSnapshot _evaluate(
    ScrollStat stat,
    int warnEvery,
    bool warnEnabled,
    int forceBlockAt,
  ) {
    return _rust.evaluate(
      todaySwipes: stat.todayScrollCount,
      sessionSwipes: stat.sessionScrollCount,
      breaksToday: stat.breaksToday,
      warnEvery: warnEvery,
      warnEnabled: warnEnabled,
      forceBlockAt: forceBlockAt,
      snoozed: stat.snoozedToday,
    );
  }

  Future<void> refreshPermissionsAndStats() async {
    final a11y = await _native.isAccessibilityEnabled();
    final battery = await _native.isBatteryOptimizationDisabled();
    final tracking = await _native.isTrackingActive();
    await refreshFromNative();
    state = state.copyWith(
      accessibilityGranted: a11y,
      batteryExempted: battery,
      trackingActive: tracking && a11y,
    );
  }

  Future<void> refreshFromNative() async {
    final nativeStats = await _native.getTodayStats();
    if (nativeStats == null) return;
    final merged = _mergeNativeStats(state.stat, nativeStats);
    final eval = _evaluate(
      merged,
      state.warnEvery,
      state.warnEnabled,
      state.forceBlockAt,
    );
    final updated = merged.copyWith(savedMinutes: eval.savedMinutes);
    await _repo.saveTodayStats(updated);
    state = state.copyWith(stat: updated, eval: eval);
  }

  Future<void> _syncNativeConfig() async {
    final packages = <String>[];
    for (final rule in state.rules) {
      if (!rule.enabled) continue;
      final def = SocialApps.findByPackage(rule.appId);
      if (def != null) {
        packages.addAll(def.allPackages);
      } else {
        packages.add(rule.packageName);
      }
    }
    await _native.setBlocklist(packages);
    await _native.setFloatingCounterEnabled(state.floatingCounterEnabled);
    await _native.setRules(
      warnEnabled: state.warnEnabled,
      warnEvery: state.warnEvery,
      forceBlockAt: state.forceBlockAt,
      languageCode: _languageCode,
    );
  }

  Future<void> updateLanguageCode(String code) async {
    _languageCode = code;
    await _syncNativeConfig();
  }

  Future<void> completeOnboarding() async {
    await _repo.setOnboardingDone(true);
    state = state.copyWith(onboardingDone: true);
    await _syncNativeConfig();
  }

  Future<void> toggleRule(String appId, bool enabled) async {
    final updated = state.rules
        .map((r) => r.appId == appId ? r.copyWith(enabled: enabled) : r)
        .toList();
    await _repo.saveAppRules(updated);
    state = state.copyWith(rules: updated);
    await _syncNativeConfig();
  }

  Future<void> setStopMode({
    required bool warnEnabled,
    int? warnEvery,
    required int forceBlockAt,
  }) async {
    final nextWarnEvery = warnEvery ?? state.warnEvery;
    await _repo.setWarnEnabled(warnEnabled);
    await _repo.setWarnEvery(nextWarnEvery);
    await _repo.setForceBlockAt(forceBlockAt);
    final eval = _evaluate(
      state.stat,
      nextWarnEvery,
      warnEnabled,
      forceBlockAt,
    );
    state = state.copyWith(
      warnEnabled: warnEnabled,
      warnEvery: nextWarnEvery,
      forceBlockAt: forceBlockAt,
      eval: eval,
    );
    await _syncNativeConfig();
  }

  Future<void> setFloatingCounter(bool enabled) async {
    await _repo.setFloatingCounterEnabled(enabled);
    state = state.copyWith(floatingCounterEnabled: enabled);
    await _native.setFloatingCounterEnabled(enabled);
  }

  Future<void> toggleTracking(bool active) async {
    if (active) {
      await _native.startTracking();
    } else {
      await _native.stopTracking();
    }
    state = state.copyWith(trackingActive: active);
  }

  Future<void> markAutostartDone(bool done) async {
    await _repo.setAutostartChecked(done);
    state = state.copyWith(autostartDone: done);
  }

  Future<void> markPopupDone(bool done) async {
    await _repo.setPopupChecked(done);
    state = state.copyWith(popupDone: done);
  }

  Future<void> snoozeForToday() async {
    final nextStat = state.stat.copyWith(snoozedToday: true);
    final eval = _evaluate(
      nextStat,
      state.warnEvery,
      state.warnEnabled,
      state.forceBlockAt,
    );
    await _repo.saveTodayStats(nextStat);
    await _native.snoozeToday();
    state = state.copyWith(stat: nextStat, eval: eval);
  }

  Future<void> resumeToday() async {
    final nextStat = state.stat.copyWith(snoozedToday: false);
    final eval = _evaluate(
      nextStat,
      state.warnEvery,
      state.warnEnabled,
      state.forceBlockAt,
    );
    await _repo.saveTodayStats(nextStat);
    await _native.clearSnooze();
    state = state.copyWith(stat: nextStat, eval: eval);
  }

  /// Simulates watching short videos locally through the Rust FFI engine for preview/testing.
  Future<UnscrollAction> simulateTestSwipes(int count, {String appId = 'instagram'}) async {
    final def = SocialApps.findByPackage(appId) ?? SocialApps.all.first;
    // Generate unique short hash via Rust FFI to exercise the deduplication pipeline.
    _rust.shortSha256Hex('${def.primaryPackage}:${state.stat.todayScrollCount}:$count');

    final perApp = Map<String, int>.from(state.stat.perAppScrolls);
    perApp[def.id] = (perApp[def.id] ?? 0) + count;
    final total = state.stat.todayScrollCount + count;
    final session = state.stat.sessionScrollCount + count;
    final prelim = state.stat.copyWith(
      todayScrollCount: total,
      sessionScrollCount: session,
      perAppScrolls: perApp,
    );
    var eval = _evaluate(
      prelim,
      state.warnEvery,
      state.warnEnabled,
      state.forceBlockAt,
    );
    final triggeredAction = eval.action;
    final breaks = triggeredAction != UnscrollAction.none
        ? state.stat.breaksToday + 1
        : state.stat.breaksToday;
    final nextSession =
        triggeredAction == UnscrollAction.checkIn ? 0 : session;
    final finalStat = prelim.copyWith(
      breaksToday: breaks,
      sessionScrollCount: nextSession,
    );
    eval = _evaluate(
      finalStat,
      state.warnEvery,
      state.warnEnabled,
      state.forceBlockAt,
    );
    final savedStat = finalStat.copyWith(savedMinutes: eval.savedMinutes);
    await _repo.saveTodayStats(savedStat);
    state = state.copyWith(stat: savedStat, eval: eval);
    return triggeredAction;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  final repo = ref.watch(appRepositoryProvider);
  final locale = ref.watch(localeProvider);
  return AppStateNotifier(
    repo,
    NativeBridge.instance,
    RustEngine.instance,
    locale.languageCode,
  );
});
