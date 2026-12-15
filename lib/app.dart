import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'core/app_theme.dart';
import 'l10n/gen/app_localizations.dart';
import 'ui/screens/home/shell.dart';
import 'ui/screens/onboarding/onboarding_screen.dart';

class ExpatMoneyApp extends StatelessWidget {
  const ExpatMoneyApp({super.key, required this.services});
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final settings = services.settings;
    return AppScope(
      services: services,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final lang = settings.language.name;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            themeMode: settings.themeMode,
            theme: AppTheme.light(lang),
            darkTheme: AppTheme.dark(lang),
            home: settings.onboardingDone
                ? const MainShell(key: ValueKey('shell'))
                : OnboardingScreen(
                    key: const ValueKey('onboarding'),
                    onDone: settings.completeOnboarding,
                  ),
          );
        },
      ),
    );
  }
}
