import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'app_scope.dart';
import 'core/app_theme.dart';
import 'core/storage.dart';
import 'l10n/gen/app_localizations.dart';
import 'services/notification_service.dart';
import 'ui/screens/planner/reminders_screen.dart';
import 'ui/widgets/app_logo.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
    };
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    runApp(const Bootstrap());
  }, (error, stack) {
    // Last-resort handler: log instead of crashing. No data leaves the device.
    debugPrint('Uncaught error: $error\n$stack');
  });
}

/// Shows an animated splash while local storage and notifications are
/// initialized, then hands over to the app.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  AppServices? _services;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final minSplash = Future<void>.delayed(const Duration(milliseconds: 900));
      final store = await SharedPrefsStore.open();
      final scheduler = LocalNotificationService();
      final services = AppServices(store: store, scheduler: scheduler);
      await minSplash;
      if (!mounted) return;
      setState(() => _services = services);
      // Background: initialize notifications and refresh scheduled reminders.
      unawaited(() async {
        await scheduler.init();
        final l = lookupAppLocalizations(services.settings.locale);
        await services.reminders.rescheduleAll(reminderText(l));
      }());
    } catch (e) {
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _services;
    if (s != null) return ExpatMoneyApp(services: s);
    return SplashView(error: _error);
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key, this.error});
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.emeraldDeep,
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 104),
                const SizedBox(height: 22),
                const Text(
                  'UAE Expat Money Toolkit',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your financial companion for living and working in the UAE.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.goldSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    kDebugMode ? '$error' : 'Something went wrong. Please restart the app.',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, decoration: TextDecoration.none),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
