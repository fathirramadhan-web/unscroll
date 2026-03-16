import 'dart:async';
import 'package:flutter/services.dart';

class NativeScrollEvent {
  const NativeScrollEvent({
    required this.packageName,
    required this.scrollCount,
    required this.isLimitReached,
  });

  final String packageName;
  final int scrollCount;
  final bool isLimitReached;
}

class NativeBridge {
  NativeBridge._();
  static final NativeBridge instance = NativeBridge._();

  static const MethodChannel _channel = MethodChannel('com.unscroll/native');
  final StreamController<NativeScrollEvent> _eventsController =
      StreamController<NativeScrollEvent>.broadcast();
  bool _initialized = false;

  Stream<NativeScrollEvent> get events => _eventsController.stream;

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onScrollDetected' || call.method == 'onLimitReached') {
        final args = (call.arguments as Map?)?.cast<String, dynamic>() ?? {};
        final pkg = args['package'] as String? ?? '';
        final count = (args['scrollCount'] as num?)?.toInt() ?? 0;
        _eventsController.add(
          NativeScrollEvent(
            packageName: pkg,
            scrollCount: count,
            isLimitReached: call.method == 'onLimitReached',
          ),
        );
      }
    });
  }

  Future<bool> isAccessibilityEnabled() async {
    try {
      return await _channel.invokeMethod<bool>('isAccessibilityEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod<void>('requestAccessibilityPermission');
    } catch (_) {}
  }

  Future<bool> isBatteryOptimizationDisabled() async {
    try {
      return await _channel.invokeMethod<bool>('isBatteryOptimizationDisabled') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestBatteryOptimization() async {
    try {
      await _channel.invokeMethod<void>('requestBatteryOptimization');
    } catch (_) {}
  }

  Future<bool> openAutostartSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openAutostartSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openPopupPermissionSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openPopupPermissionSettings') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isTrackingActive() async {
    try {
      return await _channel.invokeMethod<bool>('isTrackingActive') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> startTracking() async {
    try {
      await _channel.invokeMethod<void>('startTracking');
    } catch (_) {}
  }

  Future<void> stopTracking() async {
    try {
      await _channel.invokeMethod<void>('stopTracking');
    } catch (_) {}
  }

  Future<void> setFloatingCounterEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setFloatingCounterEnabled', {
        'enabled': enabled,
      });
    } catch (_) {}
  }

  Future<void> setBlocklist(List<String> packages) async {
    try {
      await _channel.invokeMethod<void>('setBlocklist', {
        'packages': packages,
      });
    } catch (_) {}
  }

  Future<void> setRules({
    required bool warnEnabled,
    required int warnEvery,
    required int forceBlockAt,
    required String languageCode,
  }) async {
    try {
      await _channel.invokeMethod<void>('setRules', {
        'warnEnabled': warnEnabled,
        'warnEvery': warnEvery,
        'forceBlockAt': forceBlockAt,
        'languageCode': languageCode,
      });
    } catch (_) {}
  }

  Future<void> clearSnooze() async {
    try {
      await _channel.invokeMethod<void>('clearSnooze');
    } catch (_) {}
  }

  Future<void> snoozeToday() async {
    try {
      await _channel.invokeMethod<void>('snoozeToday');
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> getTodayStats() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('getTodayStats');
      return res;
    } catch (_) {
      return null;
    }
  }
}
