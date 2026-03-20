import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/social_apps.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import '../onboarding/setup_flow.dart';
import '../overlay_preview/overlay_preview_dialog.dart';
import '../providers/app_state_provider.dart';
import '../widgets/brand.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/language_selector_sheet.dart';
import '../widgets/thank_you_sheet.dart';

class BlocklistScreen extends ConsumerWidget {
  const BlocklistScreen({super.key});

  Future<int?> _showNumberSheet(
    BuildContext context, {
    required String title,
    required String hint,
    required int initialValue,
    required String unitLabel,
    required String saveLabel,
  }) async {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _NumberSheet(
        title: title,
        hint: hint,
        initialValue: initialValue,
        unitLabel: unitLabel,
        saveLabel: saveLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);

    return Scaffold(
      body: CyberBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CyberBackButton(),
                const SizedBox(height: 16),
                Text(
                  s.settings,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 22),

                // Section: When to stop
                SectionHeader(s.whenToStop),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _SwitchRow(
                        badge: const TintedIconBadge(
                          icon: Icons.pan_tool_rounded,
                          color: AppPalette.amber,
                        ),
                        title: s.checkInsTitle,
                        subtitle: s.checkInsDesc,
                        value: state.warnEnabled,
                        onChanged: (val) => notifier.setStopMode(
                          warnEnabled: val,
                          forceBlockAt: state.forceBlockAt,
                        ),
                      ),
                      if (state.warnEnabled) ...[
                        const Divider(height: 1, indent: 68, endIndent: 16),
                        _ValueNavRow(
                          title: s.checkInEveryLabel,
                          valueText: '${state.warnEvery} ${s.swipes}',
                          valueColor: AppPalette.emeraldGlow,
                          onTap: () async {
                            final picked = await _showNumberSheet(
                              context,
                              title: s.checkInSheetTitle,
                              hint: s.checkInSheetHint,
                              initialValue: state.warnEvery,
                              unitLabel: s.swipes,
                              saveLabel: s.btnSave,
                            );
                            if (picked != null) {
                              await notifier.setStopMode(
                                warnEnabled: true,
                                warnEvery: picked,
                                forceBlockAt: state.forceBlockAt,
                              );
                            }
                          },
                        ),
                      ],
                      const Divider(height: 1, indent: 68, endIndent: 16),
                      _SwitchRow(
                        badge: const TintedIconBadge(
                          icon: Icons.lock_rounded,
                          color: AppPalette.coral,
                        ),
                        title: s.hardBlockTitle,
                        subtitle: state.forceBlockAt > 0
                            ? s.blockAfterSwipes(state.forceBlockAt)
                            : s.off,
                        value: state.forceBlockAt > 0,
                        onTapRow: () async {
                          final picked = await _showNumberSheet(
                            context,
                            title: s.hardBlockSheetTitle,
                            hint: s.hardBlockSheetHint,
                            initialValue: state.forceBlockAt > 0
                                ? state.forceBlockAt
                                : 300,
                            unitLabel: s.swipes,
                            saveLabel: s.btnSave,
                          );
                          if (picked != null) {
                            await notifier.setStopMode(
                              warnEnabled: state.warnEnabled,
                              forceBlockAt: picked,
                            );
                          }
                        },
                        onChanged: (val) async {
                          if (!val) {
                            await notifier.setStopMode(
                              warnEnabled: state.warnEnabled,
                              forceBlockAt: 0,
                            );
                            return;
                          }
                          final picked = await _showNumberSheet(
                            context,
                            title: s.hardBlockSheetTitle,
                            hint: s.hardBlockSheetHint,
                            initialValue: 300,
                            unitLabel: s.swipes,
                            saveLabel: s.btnSave,
                          );
                          if (picked != null) {
                            await notifier.setStopMode(
                              warnEnabled: state.warnEnabled,
                              forceBlockAt: picked,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),
                SectionHeader(s.appsToWatch),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: List.generate(SocialApps.all.length, (i) {
                      final app = SocialApps.all[i];
                      final rule = state.rules.firstWhere(
                        (r) => r.appId == app.id,
                        orElse: () => state.rules.first,
                      );
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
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
                                  child: Text(
                                    app.name,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppPalette.textPrimary,
                                    ),
                                  ),
                                ),
                                CupertinoSwitch(
                                  value: rule.enabled,
                                  activeTrackColor: AppPalette.emerald,
                                  inactiveTrackColor: AppPalette.border,
                                  onChanged: (val) =>
                                      notifier.toggleRule(app.id, val),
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

                const SizedBox(height: 22),
                SectionHeader(s.general),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _SwitchRow(
                        badge: const TintedIconBadge(
                          icon: Icons.tag_rounded,
                          color: AppPalette.emeraldGlow,
                        ),
                        title: s.floatingCounterTitle,
                        subtitle: s.floatingCounterDesc,
                        value: state.floatingCounterEnabled,
                        onChanged: (val) => notifier.setFloatingCounter(val),
                      ),
                      const Divider(height: 1, indent: 68, endIndent: 16),
                      _NavRow(
                        badge: const TintedIconBadge(
                          icon: Icons.language_rounded,
                          color: AppPalette.cyan,
                        ),
                        title: s.language,
                        subtitle: s.languageName,
                        onTap: () => showLanguageSelectorSheet(context),
                      ),
                      const Divider(height: 1, indent: 68, endIndent: 16),
                      _NavRow(
                        badge: TintedIconBadge(
                          icon: Icons.lock_outline_rounded,
                          color: state.allPermissionsReady
                              ? AppPalette.emeraldGlow
                              : AppPalette.amber,
                        ),
                        title: s.permissions,
                        subtitle: state.allPermissionsReady
                            ? s.allSet
                            : s.needsAction,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SetupFlowScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 68, endIndent: 16),
                      _NavRow(
                        badge: const TintedIconBadge(
                          icon: Icons.visibility_outlined,
                          color: AppPalette.violetGlow,
                        ),
                        title: s.previewBreak,
                        onTap: () => showBreakOverlayPreview(
                          context,
                          initialHardBlock: state.forceBlockAt > 0 && !state.warnEnabled,
                          isPreview: true,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),
                SectionHeader(s.supportTitle),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _NavRow(
                    badge: const TintedIconBadge(
                      icon: Icons.favorite_rounded,
                      color: AppPalette.coral,
                    ),
                    title: s.becomeSupporter,
                    subtitle: s.becomeSupporterDesc,
                    onTap: () => showThankYouSheet(context),
                  ),
                ),

                const SizedBox(height: 22),
                SectionHeader(s.about),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _NavRow(
                        badge: const TintedIconBadge(
                          icon: Icons.code_rounded,
                          color: AppPalette.textSecondary,
                        ),
                        title: s.viewSource,
                        subtitle: 'github.com/fathirramadhan-web/unscroll',
                        onTap: () async {
                          final uri = Uri.parse(
                            'https://github.com/fathirramadhan-web/unscroll',
                          );
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 68, endIndent: 16),
                      _NavRow(
                        badge: const TintedIconBadge(
                          icon: Icons.description_outlined,
                          color: AppPalette.emeraldGlow,
                        ),
                        title: s.licenses,
                        subtitle: s.licensesDesc,
                        onTap: () {
                          showLicensePage(
                            context: context,
                            applicationName: s.appName,
                            applicationVersion: '1.0.0',
                            applicationIcon: const Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: UnscrollLogoMark(size: 56),
                            ),
                            applicationLegalese: s.openSourceFooter,
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                Text(
                  s.openSourceFooter,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppPalette.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 15,
                      color: AppPalette.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.privacyNote,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppPalette.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.onTapRow,
  });

  final Widget badge;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTapRow;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapRow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            badge,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppPalette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            CupertinoSwitch(
              value: value,
              activeTrackColor: AppPalette.emerald,
              inactiveTrackColor: AppPalette.border,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueNavRow extends StatelessWidget {
  const _ValueNavRow({
    required this.title,
    required this.valueText,
    required this.valueColor,
    required this.onTap,
  });

  final String title;
  final String valueText;
  final Color valueColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(68, 14, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.textPrimary,
                ),
              ),
            ),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppPalette.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.badge,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final Widget badge;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            badge,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppPalette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppPalette.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({
    required this.title,
    required this.hint,
    required this.initialValue,
    required this.unitLabel,
    required this.saveLabel,
  });

  final String title;
  final String hint;
  final int initialValue;
  final String unitLabel;
  final String saveLabel;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialValue}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom +
        MediaQuery.of(context).viewPadding.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppPalette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              widget.hint,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.backgroundElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppPalette.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(
                        fontFamily: 'InterTight',
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  Text(
                    widget.unitLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: CyberPillButton(
                label: widget.saveLabel,
                onPressed: () {
                  final parsed = int.tryParse(_controller.text.trim());
                  if (parsed != null && parsed >= 5) {
                    Navigator.of(context).pop(parsed.clamp(5, 9999));
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
