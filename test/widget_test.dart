import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unscroll/main.dart';
import 'package:unscroll/presentation/onboarding/setup_flow.dart';
import 'package:unscroll/presentation/overlay_preview/overlay_preview_dialog.dart';
import 'package:unscroll/presentation/providers/app_state_provider.dart';
import 'package:unscroll/presentation/settings/blocklist_screen.dart';
import 'package:unscroll/presentation/widgets/accessibility_disclosure_sheet.dart';
import 'package:unscroll/services/rust_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const nativeChannel = MethodChannel('com.unscroll/native');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeChannel, (call) async {
      switch (call.method) {
        case 'isAccessibilityEnabled':
        case 'isBatteryOptimizationDisabled':
        case 'isTrackingActive':
          return false;
        case 'getTodayStats':
          return <String, dynamic>{
            'scrolls': 0,
            'interventions': 0,
            'perApp': <String, dynamic>{},
            'snoozed': false,
          };
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeChannel, null);
  });

  test('RustEngine fallback evaluates mood, progress, and break triggers', () {
    final engine = RustEngine.instance;

    final calm = engine.evaluate(
      todaySwipes: 10,
      sessionSwipes: 10,
      breaksToday: 0,
      warnEvery: 100,
      warnEnabled: true,
      forceBlockAt: 300,
      snoozed: false,
    );
    expect(calm.mood, UnscrollMood.calm);
    expect(calm.action, UnscrollAction.none);
    expect(calm.nextTarget, 100);
    expect(calm.progress, closeTo(0.1, 0.01));

    final checkIn = engine.evaluate(
      todaySwipes: 150,
      sessionSwipes: 100,
      breaksToday: 1,
      warnEvery: 100,
      warnEnabled: true,
      forceBlockAt: 300,
      snoozed: false,
    );
    expect(checkIn.mood, UnscrollMood.fried);
    expect(checkIn.action, UnscrollAction.checkIn);
    expect(checkIn.savedMinutes, 15);

    final snoozed = engine.evaluate(
      todaySwipes: 300,
      sessionSwipes: 100,
      breaksToday: 2,
      warnEvery: 100,
      warnEnabled: true,
      forceBlockAt: 300,
      snoozed: true,
    );
    expect(snoozed.action, UnscrollAction.none);

    final lockedCombo = engine.evaluate(
      todaySwipes: 43,
      sessionSwipes: 43,
      breaksToday: 2,
      warnEvery: 20,
      warnEnabled: true,
      forceBlockAt: 40,
      snoozed: true,
    );
    expect(lockedCombo.nextTarget, 40);
    expect(lockedCombo.progress, 1.0);

    final justCounting = engine.evaluate(
      todaySwipes: 63,
      sessionSwipes: 63,
      breaksToday: 0,
      warnEvery: 20,
      warnEnabled: false,
      forceBlockAt: 0,
      snoozed: false,
    );
    expect(justCounting.mood, UnscrollMood.tired);
    expect(justCounting.progress, 0.0);
    expect(engine.shortSha256Hex('@creator|clip').length, 16);
  });

  testWidgets('Unscroll onboarding flows to dashboard and settings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: UnscrollApp()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    // Step 1: Language selection
    expect(find.text('Choose your language'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: Apps selection
    expect(find.text('Which apps pull you in?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Mode selection
    expect(find.text('How should Unscroll stop you?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 4: Permissions -> Skip for now
    expect(find.text('Last step: permissions'), findsOneWidget);
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    // Dashboard rendered
    expect(find.text('Protection is off'), findsOneWidget);
    expect(find.text('Swipes today'), findsOneWidget);

    // Simulate +10 test swipes
    await tester.ensureVisible(find.text('+10 test swipes'));
    await tester.tap(find.text('+10 test swipes'));
    await tester.pumpAndSettle();
    expect(find.text('10'), findsWidgets);

    // Navigate to Settings
    await tester.ensureVisible(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Preview break screen'), 200);
    expect(find.text('Preview break screen'), findsOneWidget);
  });

  testWidgets('Simulated swipes trigger Check-in dialog at threshold', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'unscroll_onboarding_done': true,
      'unscroll_warn_enabled': true,
      'unscroll_warn_every': 20,
      'unscroll_force_block_at': 0,
    });

    await tester.pumpWidget(const ProviderScope(child: UnscrollApp()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(UnscrollApp)),
    );
    final firstAction =
        await container.read(appStateProvider.notifier).simulateTestSwipes(10);
    expect(firstAction, UnscrollAction.none);

    await tester.ensureVisible(find.text('+10 test swipes'));
    await tester.tap(find.text('+10 test swipes'));
    await tester.pumpAndSettle();

    expect(find.text('Still worth it?'), findsOneWidget);
    expect(find.text('Keep going'), findsOneWidget);
  });

  testWidgets('Native refresh keeps per-app counts aligned with native total', (
    WidgetTester tester,
  ) async {
    var nativeStats = <String, dynamic>{
      'scrolls': 3,
      'interventions': 0,
      'perApp': <String, dynamic>{'tiktok': 3},
      'snoozed': false,
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeChannel, (call) async {
      switch (call.method) {
        case 'isAccessibilityEnabled':
        case 'isBatteryOptimizationDisabled':
        case 'isTrackingActive':
          return false;
        case 'getTodayStats':
          return nativeStats;
        default:
          return null;
      }
    });
    SharedPreferences.setMockInitialValues({'unscroll_onboarding_done': true});

    await tester.pumpWidget(const ProviderScope(child: UnscrollApp()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(UnscrollApp)),
    );
    final notifier = container.read(appStateProvider.notifier);
    await notifier.simulateTestSwipes(20);
    expect(container.read(appStateProvider).stat.todayScrollCount, 23);
    expect(container.read(appStateProvider).stat.perAppScrolls['instagram'], 20);

    await notifier.refreshFromNative();
    final synced = container.read(appStateProvider).stat;
    expect(synced.todayScrollCount, 3);
    expect(synced.perAppScrolls, {'tiktok': 3});
  });

  testWidgets('Just Counting mode renders swipes today once inside ring', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'unscroll_onboarding_done': true,
      'unscroll_warn_enabled': false,
      'unscroll_force_block_at': 0,
    });

    await tester.pumpWidget(const ProviderScope(child: UnscrollApp()));
    await tester.pumpAndSettle();

    expect(find.text('Just counting. No check-ins or blocks.'), findsOneWidget);
    expect(find.text('swipes today'), findsOneWidget);
  });

  testWidgets('OverlayPreviewDialog scrolls cleanly on 360dp landscape height', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showBreakOverlayPreview(context),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.ensureVisible(find.text('Snooze for today'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Check-ins row tap toggles switch and 1080p CTAs stay visible', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({'unscroll_onboarding_done': true});

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: BlocklistScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check in every'), findsOneWidget);
    await tester.tap(find.text('Check-ins'));
    await tester.pumpAndSettle();
    expect(find.text('Check in every'), findsNothing);

    await tester.tap(find.text('Check-ins'));
    await tester.pumpAndSettle();
    expect(find.text('Check in every'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showAccessibilityDisclosure(context),
                child: const Text('Disclosure'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Disclosure'));
    await tester.pumpAndSettle();

    final agreeRect = tester.getRect(find.text('Agree and continue'));
    expect(agreeRect.bottom <= 640, isTrue);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SetupFlowScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Allow').last);
    await tester.pumpAndSettle();
    final popupAllowRect = tester.getRect(find.text('Allow').last);
    expect(popupAllowRect.bottom <= 640, isTrue);
  });

  testWidgets('Combined mode displays lock caption once hard block limit is reached', (
    WidgetTester tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeChannel, (call) async {
      switch (call.method) {
        case 'isAccessibilityEnabled':
        case 'isBatteryOptimizationDisabled':
        case 'isTrackingActive':
          return false;
        case 'getTodayStats':
          return <String, dynamic>{
            'scrolls': 43,
            'interventions': 2,
            'perApp': <String, dynamic>{'tiktok': 43},
            'snoozed': true,
          };
        default:
          return null;
      }
    });
    SharedPreferences.setMockInitialValues({
      'unscroll_onboarding_done': true,
      'unscroll_warn_enabled': true,
      'unscroll_warn_every': 20,
      'unscroll_force_block_at': 40,
    });

    await tester.pumpWidget(const ProviderScope(child: UnscrollApp()));
    await tester.pumpAndSettle();

    expect(find.text('Feeds lock at 40'), findsOneWidget);
    expect(
      find.text('Feeds stay locked for the day at 40 swipes.'),
      findsOneWidget,
    );
  });
}
