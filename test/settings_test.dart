import 'package:expatmoneytoolkit/core/app_settings.dart';
import 'package:expatmoneytoolkit/core/storage.dart';
import 'package:expatmoneytoolkit/data/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('defaults: system theme, English, onboarding pending, confirm exit on', () {
    final s = AppSettings(MemoryStore());
    expect(s.themeMode, ThemeMode.system);
    expect(s.language, AppLanguage.en);
    expect(s.onboardingDone, isFalse);
    expect(s.confirmExit, isTrue);
  });

  test('theme persists across restarts for all three options', () async {
    final store = MemoryStore();
    for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
      await AppSettings(store).setThemeMode(mode);
      expect(AppSettings(store).themeMode, mode);
    }
  });

  test('language persists', () async {
    final store = MemoryStore();
    await AppSettings(store).setLanguage(AppLanguage.ar);
    final reloaded = AppSettings(store);
    expect(reloaded.isArabic, isTrue);
    expect(reloaded.locale, const Locale('ar'));
  });

  test('onboarding completion persists and can be replayed', () async {
    final store = MemoryStore();
    await AppSettings(store).completeOnboarding();
    expect(AppSettings(store).onboardingDone, isTrue);
    await AppSettings(store).replayOnboarding();
    expect(AppSettings(store).onboardingDone, isFalse);
  });

  test('exit confirmation preference persists', () async {
    final store = MemoryStore();
    await AppSettings(store).setConfirmExit(false);
    expect(AppSettings(store).confirmExit, isFalse);
  });

  test('clearing all data restores defaults', () async {
    final store = MemoryStore();
    final s = AppSettings(store);
    await s.setThemeMode(ThemeMode.dark);
    await s.completeOnboarding();
    await DataManager(store).clearAll();
    s.reloadFromStore();
    expect(s.themeMode, ThemeMode.system);
    expect(s.onboardingDone, isFalse);
  });

  test('reset planner keeps settings and saved results', () async {
    final store = MemoryStore();
    final s = AppSettings(store);
    await s.setThemeMode(ThemeMode.dark);
    final saved = SavedCalculationsRepository(store);
    await saved.add(SavedCalculation(
      id: '1',
      tool: ToolKind.salary,
      title: 'x',
      createdAt: DateTime(2026),
      headline: 'h',
      lines: const ['a'],
    ));
    await store.setString('${StoreKeys.plannerPrefix}budget', '{}');
    await DataManager(store).resetPlanner();
    expect(store.getString('${StoreKeys.plannerPrefix}budget'), isNull);
    expect(saved.all.length, 1);
    expect(AppSettings(store).themeMode, ThemeMode.dark);
  });
}
