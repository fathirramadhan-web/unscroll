import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/social_apps.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import '../../services/native_bridge.dart';
import '../../services/rust_engine.dart';
import '../onboarding/setup_flow.dart';
import '../providers/app_state_provider.dart';
import '../widgets/accessibility_disclosure_sheet.dart';
import '../widgets/brand.dart';
import '../widgets/glass_widgets.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenSettings,
    required this.onPreviewBreak,
  });

  final VoidCallback onOpenSettings;
  final void Function({bool hardBlock}) onPreviewBreak;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appStateProvider.notifier).refreshPermissionsAndStats();
    }
  }

  Color _moodColor(UnscrollMood mood) {
    switch (mood) {
      case UnscrollMood.calm:
        return AppPalette.emeraldGlow;
      case UnscrollMood.tired:
        return AppPalette.amber;
      case UnscrollMood.fried:
        return AppPalette.coral;
    }
  }

  String _moodLabel(dynamic s, UnscrollMood mood) {
    switch (mood) {
      case UnscrollMood.calm:
        return s.moodCalm;
      case UnscrollMood.tired:
        return s.moodTired;
      case UnscrollMood.fried:
        return s.moodFried;
    }
  }

  String? _ringSubtitle(dynamic s, AppState state) {
    if (state.eval.nextTarget > 0) {
      if (state.warnEnabled &&
          (state.forceBlockAt == 0 ||
              state.eval.nextTarget < state.forceBlockAt)) {
        return s.nextCheckInAt(state.eval.nextTarget);
      }
      return s.feedsLockAt(state.eval.nextTarget);
    }
    return null;
  }

  String _captionBelowRing(dynamic s, AppState state) {
    if (state.forceBlockAt > 0 &&
        (!state.warnEnabled ||
            state.stat.todayScrollCount >= state.forceBlockAt ||
            state.warnEvery <= 0)) {
      return s.hardBlockCaption(state.forceBlockAt);
    }
    if (state.warnEnabled && state.warnEvery > 0) {
      return s.checkInEveryCaption(state.warnEvery);
    }
    return s.justCountingCaption;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final moodColor = _moodColor(state.eval.mood);
    final ringSubtitle = _ringSubtitle(s, state);
    final maxAppCount = math.max(
      1,
      state.stat.perAppScrolls.values.fold<int>(0, math.max),
    );

    return Scaffold(
      body: CyberBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppPalette.emeraldGlow,
            backgroundColor: AppPalette.surface,
            onRefresh: () => notifier.refreshPermissionsAndStats(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const UnscrollWordmark(),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: moodColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: moodColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: moodColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _moodLabel(s, state.eval.mood),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: moodColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Material(
                            color: AppPalette.surfaceGlass,
                            shape: const CircleBorder(
                              side: BorderSide(color: AppPalette.border),
                            ),
                            child: InkWell(
                              onTap: widget.onOpenSettings,
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 42,
                                height: 42,
                                child: Icon(
                                  Icons.tune_rounded,
                                  color: AppPalette.textPrimary,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Hero Cyber Calm Ring Gauge
                  Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 214,
                          height: 214,
                          child: CustomPaint(
                            painter: _CyberRingPainter(
                              progress: state.eval.progress,
                              accent: moodColor,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${state.stat.todayScrollCount}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge,
                                  ),
                                  if (ringSubtitle != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      ringSubtitle,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.textSecondary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 2),
                                  Text(
                                    s.swipesToday,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppPalette.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _captionBelowRing(s, state),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppPalette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (!state.accessibilityGranted) ...[
                    GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      tintColor: AppPalette.amber.withValues(alpha: 0.12),
                      borderColor: AppPalette.amber.withValues(alpha: 0.4),
                      child: Row(
                        children: [
                          const TintedIconBadge(
                            icon: Icons.priority_high_rounded,
                            color: AppPalette.amber,
                            size: 36,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.finishSetupTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppPalette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.finishSetupDesc,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppPalette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          CyberPillButton(
                            label: s.btnContinue,
                            compact: true,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SetupFlowScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (state.stat.snoozedToday) ...[
                    GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      tintColor: AppPalette.violet.withValues(alpha: 0.14),
                      borderColor: AppPalette.violetGlow.withValues(alpha: 0.4),
                      child: Row(
                        children: [
                          const TintedIconBadge(
                            icon: Icons.bedtime_outlined,
                            color: AppPalette.violetGlow,
                            size: 36,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.snoozedTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppPalette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.snoozedDesc,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppPalette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          CyberPillButton(
                            label: s.resumeBtn,
                            compact: true,
                            onPressed: () => notifier.resumeToday(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Protection Switch Card
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    borderColor: state.trackingActive
                        ? AppPalette.emerald.withValues(alpha: 0.45)
                        : AppPalette.border,
                    child: Row(
                      children: [
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: state.trackingActive
                                ? AppPalette.emeraldGlow
                                : AppPalette.textMuted,
                            boxShadow: state.trackingActive
                                ? [
                                    BoxShadow(
                                      color: AppPalette.emeraldGlow
                                          .withValues(alpha: 0.6),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.trackingActive
                                    ? s.protectionOn
                                    : s.protectionOff,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppPalette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.trackingActive
                                    ? s.protectionOnDesc
                                    : s.protectionOffDesc,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppPalette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        CupertinoSwitch(
                          value: state.trackingActive,
                          activeTrackColor: AppPalette.emerald,
                          inactiveTrackColor: AppPalette.border,
                          onChanged: (val) async {
                            if (val && !state.accessibilityGranted) {
                              final agreed =
                                  await showAccessibilityDisclosure(context);
                              if (agreed) {
                                await NativeBridge.instance
                                    .requestAccessibilityPermission();
                              }
                              return;
                            }
                            await notifier.toggleTracking(val);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 3-Column Summary Stat Bar
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 18,
                    ),
                    child: Row(
                      children: [
                        _StatCell(
                          value: '${state.stat.todayScrollCount}',
                          label: s.statToday,
                          accent: AppPalette.textPrimary,
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: AppPalette.border,
                        ),
                        _StatCell(
                          value: '${state.stat.breaksToday}',
                          label: s.statBreaks,
                          accent: AppPalette.violetGlow,
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: AppPalette.border,
                        ),
                        _StatCell(
                          value: '${state.stat.savedMinutes}m',
                          label: s.statSaved,
                          accent: AppPalette.emeraldGlow,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SectionHeader(s.swipesTodayHeader),
                      TextButton.icon(
                        onPressed: () async {
                          final action = await notifier.simulateTestSwipes(10);
                          if (!mounted) return;
                          if (action == UnscrollAction.hardBlock) {
                            widget.onPreviewBreak(hardBlock: true);
                          } else if (action == UnscrollAction.checkIn) {
                            widget.onPreviewBreak(hardBlock: false);
                          }
                        },
                        icon: const Icon(
                          Icons.bolt_rounded,
                          size: 15,
                          color: AppPalette.emeraldGlow,
                        ),
                        label: Text(
                          s.demoSwipeBtn,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.emeraldGlow,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Per-app breakdown card
                  GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: List.generate(SocialApps.all.length, (i) {
                        final app = SocialApps.all[i];
                        final count = state.stat.perAppScrolls[app.id] ?? 0;
                        final fraction = (count / maxAppCount).clamp(0.0, 1.0);

                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                      app.assetPath,
                                      width: 34,
                                      height: 34,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          app.name,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppPalette.textPrimary,
                                          ),
                                        ),
                                        if (count > 0) ...[
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            child: LinearProgressIndicator(
                                              value: fraction,
                                              minHeight: 4,
                                              backgroundColor:
                                                  AppPalette.surfaceHover,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                app.accentColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '$count',
                                    style: const TextStyle(
                                      fontFamily: 'InterTight',
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppPalette.textSecondary,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < SocialApps.all.length - 1)
                              const Divider(
                                height: 1,
                                indent: 64,
                                endIndent: 16,
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    required this.accent,
  });

  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'InterTight',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CyberRingPainter extends CustomPainter {
  _CyberRingPainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 14;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = AppPalette.surfaceHover
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Subtle outer ambient glow ring
    final glowPaint = Paint()
      ..color = accent.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 10
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, radius, glowPaint);

    if (progress <= 0.005) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [
          AppPalette.emeraldGlow,
          AppPalette.cyan,
          accent,
        ],
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, sweep, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _CyberRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accent != accent;
}
