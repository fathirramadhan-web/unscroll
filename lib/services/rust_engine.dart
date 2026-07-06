import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

enum UnscrollMood { calm, tired, fried }

enum UnscrollAction { none, checkIn, hardBlock }

class UnscrollEvalSnapshot {
  const UnscrollEvalSnapshot({
    required this.mood,
    required this.action,
    required this.nextTarget,
    required this.progress,
    required this.savedMinutes,
  });

  final UnscrollMood mood;
  final UnscrollAction action;
  final int nextTarget;
  final double progress;
  final int savedMinutes;
}

final class _UnscrollEvalResult extends Struct {
  @Uint8()
  external int mood;

  @Uint8()
  external int action;

  @Uint32()
  external int nextTarget;

  @Uint32()
  external int progressPermille;

  @Uint32()
  external int savedMinutes;
}

typedef _EvalStateNative = _UnscrollEvalResult Function(
  Uint32 todaySwipes,
  Uint32 sessionSwipes,
  Uint32 breaksToday,
  Uint32 warnEvery,
  Bool warnEnabled,
  Uint32 forceBlockAt,
  Bool snoozed,
);
typedef _EvalStateDart = _UnscrollEvalResult Function(
  int todaySwipes,
  int sessionSwipes,
  int breaksToday,
  int warnEvery,
  bool warnEnabled,
  int forceBlockAt,
  bool snoozed,
);

typedef _FingerprintNative = Uint64 Function(Pointer<Uint8> ptr, IntPtr len);
typedef _FingerprintDart = int Function(Pointer<Uint8> ptr, int len);

typedef _Sha256HexNative = IntPtr Function(
  Pointer<Uint8> ptr,
  IntPtr len,
  Pointer<Uint8> outPtr,
  IntPtr outCap,
);
typedef _Sha256HexDart = int Function(
  Pointer<Uint8> ptr,
  int len,
  Pointer<Uint8> outPtr,
  int outCap,
);

/// FFI bridge to `libunscroll_core.so` (Rust) with pure-Dart fallback for host unit tests.
class RustEngine {
  RustEngine._() {
    if (Platform.isAndroid) {
      try {
        final lib = DynamicLibrary.open('libunscroll_core.so');
        _evalState = lib
            .lookup<NativeFunction<_EvalStateNative>>('unscroll_evaluate_state')
            .asFunction<_EvalStateDart>();
        _fingerprint = lib
            .lookup<NativeFunction<_FingerprintNative>>('unscroll_fingerprint_u64')
            .asFunction<_FingerprintDart>();
        _sha256Hex = lib
            .lookup<NativeFunction<_Sha256HexNative>>('unscroll_sha256_short_hex')
            .asFunction<_Sha256HexDart>();
      } catch (_) {
        // Fallback path remains active when running in test harness without JNI libs.
      }
    }
  }

  static final RustEngine instance = RustEngine._();

  _EvalStateDart? _evalState;
  _FingerprintDart? _fingerprint;
  _Sha256HexDart? _sha256Hex;

  bool get isNativeLoaded => _evalState != null;

  UnscrollEvalSnapshot evaluate({
    required int todaySwipes,
    required int sessionSwipes,
    required int breaksToday,
    required int warnEvery,
    required bool warnEnabled,
    required int forceBlockAt,
    required bool snoozed,
  }) {
    final fn = _evalState;
    if (fn != null) {
      final res = fn(
        todaySwipes,
        sessionSwipes,
        breaksToday,
        warnEvery,
        warnEnabled,
        forceBlockAt,
        snoozed,
      );
      return UnscrollEvalSnapshot(
        mood: UnscrollMood.values[res.mood.clamp(0, 2)],
        action: UnscrollAction.values[res.action.clamp(0, 2)],
        nextTarget: res.nextTarget,
        progress: (res.progressPermille / 1000.0).clamp(0.0, 1.0),
        savedMinutes: res.savedMinutes,
      );
    }

    return _evaluateFallback(
      todaySwipes: todaySwipes,
      sessionSwipes: sessionSwipes,
      breaksToday: breaksToday,
      warnEvery: warnEvery,
      warnEnabled: warnEnabled,
      forceBlockAt: forceBlockAt,
      snoozed: snoozed,
    );
  }

  int fingerprint64(String input) {
    final bytes = utf8.encode(input);
    final fn = _fingerprint;
    if (fn != null && bytes.isNotEmpty) {
      final ptr = calloc<Uint8>(bytes.length);
      try {
        ptr.asTypedList(bytes.length).setAll(0, bytes);
        return fn(ptr, bytes.length);
      } finally {
        calloc.free(ptr);
      }
    }
    var hash = 0xcbf29ce484222325;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
    }
    return hash;
  }

  String shortSha256Hex(String input) {
    final bytes = utf8.encode(input);
    final fn = _sha256Hex;
    if (fn != null) {
      final inPtr = calloc<Uint8>(bytes.isEmpty ? 1 : bytes.length);
      final outPtr = calloc<Uint8>(16);
      try {
        if (bytes.isNotEmpty) {
          inPtr.asTypedList(bytes.length).setAll(0, bytes);
        }
        final written = fn(inPtr, bytes.length, outPtr, 16);
        if (written == 16) {
          return ascii.decode(outPtr.asTypedList(16));
        }
      } finally {
        calloc.free(inPtr);
        calloc.free(outPtr);
      }
    }
    final val = fingerprint64(input);
    final hi = ((val >> 32) & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    final lo = (val & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return '$hi$lo';
  }

  UnscrollEvalSnapshot _evaluateFallback({
    required int todaySwipes,
    required int sessionSwipes,
    required int breaksToday,
    required int warnEvery,
    required bool warnEnabled,
    required int forceBlockAt,
    required bool snoozed,
  }) {
    final activeWarnEvery = warnEnabled ? warnEvery : 0;
    final ref = forceBlockAt > 0
        ? forceBlockAt
        : (activeWarnEvery > 0 ? activeWarnEvery * 2 : 150);
    final ratio = ref == 0 ? 0 : (todaySwipes * 100) ~/ ref;
    final mood = (ratio >= 80 || todaySwipes >= 150)
        ? UnscrollMood.fried
        : (ratio >= 45 || todaySwipes >= 60)
            ? UnscrollMood.tired
            : UnscrollMood.calm;

    final int nextTarget;
    if (forceBlockAt > 0 && (!warnEnabled || warnEvery <= 0)) {
      nextTarget = forceBlockAt;
    } else if (warnEnabled && warnEvery > 0) {
      final candidate = ((todaySwipes ~/ warnEvery) + 1) * warnEvery;
      nextTarget = (forceBlockAt > 0 && candidate > forceBlockAt)
          ? forceBlockAt
          : candidate;
    } else {
      nextTarget = 0;
    }

    double progress = 0;
    if (forceBlockAt > 0 &&
        (todaySwipes >= forceBlockAt || !warnEnabled || warnEvery <= 0)) {
      progress = (todaySwipes / forceBlockAt).clamp(0.0, 1.0);
    } else if (warnEnabled && warnEvery > 0) {
      final mod = todaySwipes % warnEvery;
      if (todaySwipes > 0 && mod == 0) {
        progress = 1.0;
      } else if (forceBlockAt > 0 && nextTarget == forceBlockAt) {
        final cycleStart = (todaySwipes ~/ warnEvery) * warnEvery;
        final span = forceBlockAt - cycleStart;
        progress = span <= 0
            ? 1.0
            : ((todaySwipes - cycleStart) / span).clamp(0.0, 1.0);
      } else {
        progress = mod / warnEvery;
      }
    }

    UnscrollAction action = UnscrollAction.none;
    if (!snoozed) {
      if (forceBlockAt > 0 && todaySwipes >= forceBlockAt) {
        action = UnscrollAction.hardBlock;
      } else if (warnEnabled && warnEvery > 0 && sessionSwipes >= warnEvery) {
        action = UnscrollAction.checkIn;
      }
    }

    final savedMinutes =
        breaksToday == 0 ? 0 : breaksToday * 15 + (todaySwipes > 0 && breaksToday > 1 ? breaksToday * 2 : 0);

    return UnscrollEvalSnapshot(
      mood: mood,
      action: action,
      nextTarget: nextTarget,
      progress: progress,
      savedMinutes: savedMinutes,
    );
  }
}
