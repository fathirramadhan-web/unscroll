import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import '../../services/native_bridge.dart';
import '../providers/app_state_provider.dart';
import '../widgets/accessibility_disclosure_sheet.dart';
import '../widgets/glass_widgets.dart';

class SetupFlowScreen extends ConsumerStatefulWidget {
  const SetupFlowScreen({super.key});

  @override
  ConsumerState<SetupFlowScreen> createState() => _SetupFlowScreenState();
}

class _SetupFlowScreenState extends ConsumerState<SetupFlowScreen>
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

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      body: CyberBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CyberBackButton(),
                const SizedBox(height: 20),
                Text(
                  s.permissions,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  s.setupDesc,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                const PermissionStepsList(showExtendedSteps: true),
                const SizedBox(height: 18),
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
            ),
          ),
        ),
      ),
    );
  }
}

class PermissionStepsList extends ConsumerWidget {
  const PermissionStepsList({
    super.key,
    this.showExtendedSteps = false,
  });

  final bool showExtendedSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);

    return Column(
      children: [
        _PermissionStepCard(
          stepNumber: 1,
          title: s.stepAccessTitle,
          description: s.stepAccessDesc,
          granted: state.accessibilityGranted,
          actionLabel: state.accessibilityGranted ? s.btnAllowed : s.btnAllow,
          onTap: () async {
            final agreed = await showAccessibilityDisclosure(context);
            if (!agreed) return;
            await NativeBridge.instance.requestAccessibilityPermission();
          },
        ),
        const SizedBox(height: 12),
        _PermissionStepCard(
          stepNumber: 2,
          title: s.stepBatteryTitle,
          description: s.stepBatteryDesc,
          granted: state.batteryExempted,
          actionLabel: state.batteryExempted ? s.btnAllowed : s.btnAllow,
          onTap: () async {
            await NativeBridge.instance.requestBatteryOptimization();
          },
        ),
        if (showExtendedSteps) ...[
          const SizedBox(height: 12),
          _PermissionStepCard(
            stepNumber: 3,
            title: s.stepAutostartTitle,
            description: s.stepAutostartDesc,
            granted: state.autostartDone,
            actionLabel: state.autostartDone ? s.btnAllowed : s.btnAllow,
            onTap: () async {
              await NativeBridge.instance.openAutostartSettings();
              await notifier.markAutostartDone(true);
            },
          ),
          const SizedBox(height: 12),
          _PermissionStepCard(
            stepNumber: 4,
            title: s.stepPopupTitle,
            description: s.stepPopupDesc,
            granted: state.popupDone,
            actionLabel: state.popupDone ? s.btnAllowed : s.btnAllow,
            onTap: () async {
              await NativeBridge.instance.openPopupPermissionSettings();
              await notifier.markPopupDone(true);
            },
          ),
        ],
      ],
    );
  }
}

class _PermissionStepCard extends StatelessWidget {
  const _PermissionStepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.granted,
    required this.actionLabel,
    required this.onTap,
  });

  final int stepNumber;
  final String title;
  final String description;
  final bool granted;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      borderColor: granted
          ? AppPalette.emerald.withValues(alpha: 0.45)
          : AppPalette.border,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: granted ? AppPalette.emeraldSoft : AppPalette.surfaceHover,
              border: Border.all(
                color: granted ? AppPalette.emeraldGlow : AppPalette.border,
              ),
            ),
            child: Center(
              child: granted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: AppPalette.emeraldGlow,
                    )
                  : Text(
                      '$stepNumber',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppPalette.textPrimary,
                      ),
                    ),
            ),
          ),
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
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CyberPillButton(
            label: actionLabel,
            compact: true,
            secondary: granted,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
