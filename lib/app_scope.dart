import 'package:material_ui/material_ui.dart';

import 'core/app_settings.dart';
import 'core/format.dart';
import 'core/storage.dart';
import 'data/reminders_repository.dart';
import 'data/repositories.dart';
import 'l10n/gen/app_localizations.dart';
import 'services/notification_service.dart';

/// Everything the UI needs, created once at startup.
class AppServices {
  AppServices({required this.store, required this.scheduler})
      : settings = AppSettings(store),
        saved = SavedCalculationsRepository(store),
        offers = JobOffersRepository(store),
        reminders = RemindersRepository(store, scheduler),
        data = DataManager(store);

  final KeyValueStore store;
  final ReminderScheduler scheduler;
  final AppSettings settings;
  final SavedCalculationsRepository saved;
  final JobOffersRepository offers;
  final RemindersRepository reminders;
  final DataManager data;

  FormMemory memory(String key) => FormMemory(store, '${StoreKeys.plannerPrefix}$key');
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}

extension AppContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  AppServices get services => AppScope.of(this);
  Fmt get fmt => Fmt(Localizations.localeOf(this).languageCode);
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
