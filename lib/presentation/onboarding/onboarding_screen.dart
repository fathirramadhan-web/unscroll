import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/social_apps.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_palette.dart';
import '../providers/app_state_provider.dart';
import '../widgets/brand.dart';
import '../widgets/glass_widgets.dart';
import 'setup_flow.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with WidgetsBindingObserver {
  int _step = 0;
  bool _blockMode = false;
  late TextEditingController _limitController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _limitController = TextEditingController(text: '100');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _limitController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appStateProvider.notifier).refreshPermissionsAndStats();
    }
  }

  void _nextStep() {
    if (_step == 2) {
      final parsed = int.tryParse(_limitController.text.trim()) ?? (_blockMode ? 300 : 100);
      final clamped = parsed.clamp(5, 9999);
      ref.read(appStateProvider.notifier).setStopMode(
            warnEnabled: !_blockMode,
            warnEvery: _blockMode ? 100 : clamped,
            forceBlockAt: _blockMode ? clamped : 0,
          );
    }

    if (_step < 3) {
      setState(() => _step += 1);
    } else {
      ref.read(appStateProvider.notifier).completeOnboarding();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(appStateProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      body: CyberBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (_step > 0) ...[
                      CyberBackButton(onPressed: _prevStep),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Row(
                        children: List.generate(4, (index) {
                          final active = index <= _step;
                          return Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: active
                                    ? const LinearGradient(
                                        colors: [
                                          AppPalette.emeraldGlow,
                                          AppPalette.violetGlow,
                                        ],
                                      )
                                    : null,
                                color: active ? null : AppPalette.border,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (_step == 0) ...[
                  const UnscrollWordmark(),
                  const SizedBox(height: 18),
                ],
                Text(
                  s.stepOf(_step + 1, 4),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppPalette.emeraldGlow,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _titleForStep(s),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  _descForStep(s),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: _buildStepBody(context, s, state, locale.languageCode),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: CyberPillButton(
                    label: _step == 3 && !state.allPermissionsReady
                        ? s.btnSkipForNow
                        : s.btnContinue,
                    onPressed: _nextStep,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _titleForStep(dynamic s) {
    switch (_step) {
      case 0:
        return s.obLangTitle;
      case 1:
        return s.obAppsTitle;
      case 2:
        return s.obModeTitle;
      default:
        return s.obPermTitle;
    }
  }

  String _descForStep(dynamic s) {
    switch (_step) {
      case 0:
        return s.obLangDesc;
      case 1:
        return s.obAppsDesc;
      case 2:
        return s.obModeDesc;
      default:
        return s.obPermDesc;
    }
  }

  Widget _buildStepBody(
    BuildContext context,
    dynamic s,
    AppState state,
    String currentLang,
  ) {
    switch (_step) {
      case 0:
        return Column(
          children: [
            _LanguageCard(
              code: 'EN',
              name: 'English',
              selected: currentLang == 'en',
              onTap: () async {
                await ref.read(localeProvider.notifier).setLanguage('en');
                await ref.read(appStateProvider.notifier).updateLanguageCode('en');
              },
            ),
            const SizedBox(height: 12),
            _LanguageCard(
              code: 'ID',
              name: 'Bahasa Indonesia',
              selected: currentLang == 'id',
              onTap: () async {
                await ref.read(localeProvider.notifier).setLanguage('id');
                await ref.read(appStateProvider.notifier).updateLanguageCode('id');
              },
            ),
          ],
        );
      case 1:
        final width = MediaQuery.of(context).size.width;
        final crossCount = width > 900 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: width > 900 ? 1.7 : 1.15,
          ),
          itemCount: SocialApps.all.length,
          itemBuilder: (ctx, i) {
            final app = SocialApps.all[i];
            final rule = state.rules.firstWhere(
              (r) => r.appId == app.id,
              orElse: () => state.rules.first,
            );
            final selected = rule.enabled;
            return GlassCard(
              padding: const EdgeInsets.all(16),
              borderColor: selected
                  ? AppPalette.emeraldGlow.withValues(alpha: 0.7)
                  : AppPalette.border,
              tintColor: selected
                  ? AppPalette.emerald.withValues(alpha: 0.08)
                  : null,
              onTap: () => ref
                  .read(appStateProvider.notifier)
                  .toggleRule(app.id, !selected),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          app.assetPath,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? AppPalette.emeraldGlow
                              : Colors.transparent,
                          border: Border.all(
                            color: selected
                                ? AppPalette.emeraldGlow
                                : AppPalette.textMuted,
                            width: 1.5,
                          ),
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: Color(0xFF04140E),
                              )
                            : null,
                      ),
                    ],
                  ),
                  Text(
                    app.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ModeCard(
              icon: Icons.pan_tool_rounded,
              iconColor: AppPalette.amber,
              title: s.modeWarnTitle,
              desc: s.modeWarnDesc,
              selected: !_blockMode,
              onTap: () {
                setState(() {
                  _blockMode = false;
                  _limitController.text = '100';
                });
              },
            ),
            const SizedBox(height: 12),
            _ModeCard(
              icon: Icons.lock_rounded,
              iconColor: AppPalette.coral,
              title: s.modeBlockTitle,
              desc: s.modeBlockDesc,
              selected: _blockMode,
              onTap: () {
                setState(() {
                  _blockMode = true;
                  _limitController.text = '300';
                });
              },
            ),
            const SizedBox(height: 18),
            Text(
              _blockMode ? s.blockAfterLabel : s.remindMeEvery,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppPalette.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _limitController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(
                        fontFamily: 'InterTight',
                        fontSize: 28,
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
                    s.swipes,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: (_blockMode ? [150, 250, 300, 500] : [25, 50, 100, 150])
                  .map((preset) => ActionChip(
                        label: Text('$preset'),
                        backgroundColor: AppPalette.surface,
                        side: const BorderSide(color: AppPalette.border),
                        labelStyle: const TextStyle(
                          color: AppPalette.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        onPressed: () {
                          setState(() => _limitController.text = '$preset');
                        },
                      ))
                  .toList(),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PermissionStepsList(showExtendedSteps: false),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: AppPalette.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.privacyNote,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppPalette.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.code,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      borderColor: selected
          ? AppPalette.emeraldGlow.withValues(alpha: 0.75)
          : AppPalette.border,
      tintColor: selected ? AppPalette.emerald.withValues(alpha: 0.08) : null,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppPalette.surfaceHover,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppPalette.border),
            ),
            child: Center(
              child: Text(
                code,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppPalette.emeraldGlow,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppPalette.textPrimary,
              ),
            ),
          ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppPalette.emeraldGlow : Colors.transparent,
              border: Border.all(
                color: selected ? AppPalette.emeraldGlow : AppPalette.textMuted,
                width: 1.5,
              ),
            ),
            child: selected
                ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Color(0xFF04140E),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.desc,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String desc;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: selected
          ? AppPalette.emeraldGlow.withValues(alpha: 0.75)
          : AppPalette.border,
      tintColor: selected ? AppPalette.emerald.withValues(alpha: 0.08) : null,
      onTap: onTap,
      child: Row(
        children: [
          TintedIconBadge(icon: icon, color: iconColor, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppPalette.emeraldGlow : Colors.transparent,
              border: Border.all(
                color: selected ? AppPalette.emeraldGlow : AppPalette.textMuted,
                width: 1.5,
              ),
            ),
            child: selected
                ? const Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: Color(0xFF04140E),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
