import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import '../providers/app_state_provider.dart';
import '../widgets/glass_widgets.dart';

Future<void> showBreakOverlayPreview(
  BuildContext context, {
  bool initialHardBlock = false,
  bool isPreview = true,
}) async {
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: isPreview,
    barrierLabel: 'BreakOverlay',
    barrierColor: Colors.black.withValues(alpha: 0.78),
    pageBuilder: (ctx, _, _) => OverlayPreviewDialog(
      initialHardBlock: initialHardBlock,
      isPreview: isPreview,
    ),
  );
}

class OverlayPreviewDialog extends ConsumerStatefulWidget {
  const OverlayPreviewDialog({
    super.key,
    this.initialHardBlock = false,
    this.isPreview = true,
  });

  final bool initialHardBlock;
  final bool isPreview;

  @override
  ConsumerState<OverlayPreviewDialog> createState() =>
      _OverlayPreviewDialogState();
}

class _OverlayPreviewDialogState extends ConsumerState<OverlayPreviewDialog> {
  late bool _hardBlock;

  @override
  void initState() {
    super.initState();
    _hardBlock = widget.initialHardBlock;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(appStateProvider);
    final blockLimit = state.forceBlockAt > 0 ? state.forceBlockAt : 300;
    final checkInCount = state.warnEvery > 0 ? state.warnEvery : 100;
    final displayCount = state.stat.todayScrollCount > 0
        ? state.stat.todayScrollCount
        : checkInCount;

    return Material(
      color: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: GlassCard(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                  borderRadius: 28,
                  tintColor: const Color(0xEE0B0F18),
                  borderColor: (_hardBlock
                          ? AppPalette.coral
                          : AppPalette.emeraldGlow)
                      .withValues(alpha: 0.4),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      if (widget.isPreview) ...[
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppPalette.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppPalette.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ModeTab(
                                label: s.previewModeCheckIn,
                                selected: !_hardBlock,
                                accent: AppPalette.emeraldGlow,
                                onTap: () => setState(() => _hardBlock = false),
                              ),
                              _ModeTab(
                                label: s.previewModeHardBlock,
                                selected: _hardBlock,
                                accent: AppPalette.coral,
                                onTap: () => setState(() => _hardBlock = true),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      Text(
                        _hardBlock ? s.breakHardBlockTitle : s.breakCheckInTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _hardBlock
                            ? s.breakHardBlockBody(blockLimit)
                            : s.breakCheckInQuote,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: AppPalette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: (_hardBlock
                                  ? AppPalette.coral
                                  : AppPalette.emerald)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: (_hardBlock
                                    ? AppPalette.coral
                                    : AppPalette.emeraldGlow)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _hardBlock
                              ? s.feedsLockAt(blockLimit)
                              : s.swipesInARow(displayCount),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _hardBlock
                                ? AppPalette.coral
                                : AppPalette.emeraldGlow,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: CyberPillButton(
                          label: s.stopHere,
                          danger: _hardBlock,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      if (!_hardBlock) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: CyberPillButton(
                            label: s.keepGoing,
                            secondary: true,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(appStateProvider.notifier)
                              .snoozeForToday();
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: Text(
                          s.snoozeForToday,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.textSecondary,
                          ),
                        ),
                      ),
                      if (widget.isPreview) ...[
                        const SizedBox(height: 2),
                        Text(
                          s.breakPreviewBadge,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppPalette.textMuted,
                          ),
                        ),
                      ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? accent : AppPalette.textSecondary,
          ),
        ),
      ),
    );
  }
}
