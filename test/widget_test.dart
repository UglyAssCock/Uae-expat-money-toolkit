import 'package:expatmoneytoolkit/app.dart';
import 'package:expatmoneytoolkit/app_scope.dart';
import 'package:expatmoneytoolkit/core/app_settings.dart';
import 'package:expatmoneytoolkit/core/storage.dart';
import 'package:expatmoneytoolkit/l10n/gen/app_localizations.dart';
import 'package:expatmoneytoolkit/services/ads_service.dart';
import 'package:expatmoneytoolkit/services/notification_service.dart';
import 'package:expatmoneytoolkit/ui/tool_registry.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => AdsService.instance.enabled = false);

  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  Future<AppServices> pumpApp(
    WidgetTester tester, {
    bool onboarded = true,
    AppLanguage language = AppLanguage.en,
    ThemeMode theme = ThemeMode.light,
    bool confirmExit = true,
    Size size = const Size(400, 860),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final store = MemoryStore();
    final services = AppServices(store: store, scheduler: FakeScheduler());
    if (onboarded) await services.settings.completeOnboarding();
    await services.settings.setLanguage(language);
    await services.settings.setThemeMode(theme);
    await services.settings.setConfirmExit(confirmExit);
    await tester.pumpWidget(ExpatMoneyApp(services: services));
    await tester.pumpAndSettle();
    return services;
  }

  List<String> recordPlatformCalls(WidgetTester tester) {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    return calls;
  }

  testWidgets('first launch shows onboarding and completes it', (tester) async {
    final s = await pumpApp(tester, onboarded: false);
    expect(find.text(en.onb1Title), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('onboardingNext')));
      await tester.pumpAndSettle();
    }
    expect(find.text(en.onb4Title), findsOneWidget);
    expect(find.text(en.getStarted), findsOneWidget);
    await tester.tap(find.text(en.getStarted));
    await tester.pumpAndSettle();
    expect(s.settings.onboardingDone, isTrue);
    expect(find.text(en.financialTools), findsOneWidget);
  });

  testWidgets('onboarding can be skipped', (tester) async {
    final s = await pumpApp(tester, onboarded: false);
    await tester.tap(find.byKey(const Key('onboardingSkip')));
    await tester.pumpAndSettle();
    expect(s.settings.onboardingDone, isTrue);
  });

  testWidgets('Arabic uses right-to-left layout and Arabic strings', (tester) async {
    await pumpApp(tester, language: AppLanguage.ar);
    expect(find.text(ar.financialTools), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text(ar.financialTools)));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('three-way theme selector applies immediately', (tester) async {
    final s = await pumpApp(tester, theme: ThemeMode.dark);
    BuildContext ctx() => tester.element(find.text(en.financialTools));
    expect(Theme.of(ctx()).brightness, Brightness.dark);

    await tester.tap(find.text(en.navSettings).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.themeLight));
    await tester.pumpAndSettle();
    expect(s.settings.themeMode, ThemeMode.light);
    expect(Theme.of(tester.element(find.text(en.theme))).brightness, Brightness.light);

    await tester.tap(find.text(en.themeSystem));
    await tester.pumpAndSettle();
    expect(s.settings.themeMode, ThemeMode.system);
  });

  testWidgets('back on Home asks for confirmation; Cancel keeps the app open', (tester) async {
    final calls = recordPlatformCalls(tester);
    await pumpApp(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.exitTitle), findsOneWidget);

    // A second back press while the dialog is open closes only the dialog.
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    expect(find.text(en.exitTitle), findsNothing);
    expect(calls, isNot(contains('SystemNavigator.pop')));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.exit));
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('back exits without a dialog when confirmation is disabled', (tester) async {
    final calls = recordPlatformCalls(tester);
    await pumpApp(tester, confirmExit: false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.exitTitle), findsNothing);
    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('back on another tab returns to Home instead of exiting', (tester) async {
    final calls = recordPlatformCalls(tester);
    await pumpApp(tester);
    await tester.tap(find.text(en.navPlanner).last);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.exitTitle), findsNothing);
    expect(find.text(en.financialTools), findsOneWidget);
    expect(calls, isNot(contains('SystemNavigator.pop')));
  });

  testWidgets('back inside a calculator returns to the previous screen', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(en.toolGratuity).first);
    await tester.pumpAndSettle();
    expect(find.text(en.basicMonthlySalary), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.exitTitle), findsNothing);
    expect(find.text(en.financialTools), findsOneWidget);
  });

  testWidgets('exit confirmation toggle in Settings persists', (tester) async {
    final s = await pumpApp(tester);
    await tester.tap(find.text(en.navSettings).last);
    await tester.pumpAndSettle();
    final toggle = find.byKey(const Key('confirmExitSwitch'));
    await tester.scrollUntilVisible(toggle, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(s.settings.confirmExit, isFalse);
    expect(AppSettings(s.store).confirmExit, isFalse);
  });

  testWidgets('salary calculator computes take-home pay from input', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(en.toolSalary).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, en.basicSalary), '6000');
    await tester.enterText(find.widgetWithText(TextField, en.housingAllowance), '3000');
    await tester.pumpAndSettle();
    expect(find.textContaining('9,000'), findsWidgets);
  });

  for (final size in const [Size(320, 640), Size(800, 1280)]) {
    testWidgets('every tool opens without layout errors at ${size.width}x${size.height}', (tester) async {
      for (final language in AppLanguage.values) {
        await pumpApp(tester, size: size, language: language, theme: ThemeMode.dark);
        final l = language == AppLanguage.en ? en : ar;
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        for (final id in ToolId.values) {
          final info = toolInfo(l, id);
          if (info.builder == null) continue;
          nav.push(MaterialPageRoute(builder: info.builder!));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$id $language');
          nav.pop();
          await tester.pumpAndSettle();
        }
      }
    });
  }
}
