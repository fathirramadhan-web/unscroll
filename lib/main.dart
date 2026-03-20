import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/localization/locale_provider.dart';
import 'core/theme/app_palette.dart';
import 'core/theme/app_theme.dart';
import 'presentation/dashboard/dashboard_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/overlay_preview/overlay_preview_dialog.dart';
import 'presentation/providers/app_state_provider.dart';
import 'presentation/settings/blocklist_screen.dart';
import 'presentation/widgets/brand.dart';
import 'presentation/widgets/glass_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: UnscrollApp()));
}

class UnscrollApp extends ConsumerWidget {
  const UnscrollApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Unscroll',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: locale,
      supportedLocales: const [
        Locale('en'),
        Locale('id'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _RootGate(),
    );
  }
}

class _RootGate extends ConsumerWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);

    if (!state.initialized) {
      return const Scaffold(
        body: CyberBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                UnscrollLogoMark(size: 72),
                SizedBox(height: 18),
                CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppPalette.emeraldGlow,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!state.onboardingDone) {
      return const OnboardingScreen();
    }

    return DashboardScreen(
      onOpenSettings: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BlocklistScreen()),
        );
      },
      onPreviewBreak: ({bool hardBlock = false}) {
        showBreakOverlayPreview(
          context,
          initialHardBlock: hardBlock,
          isPreview: false,
        );
      },
    );
  }
}
