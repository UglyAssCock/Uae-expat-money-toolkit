import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../services/ads_service.dart';
import '../settings/settings_screen.dart';
import 'calculators_tab.dart';
import 'home_tab.dart';
import 'planner_tab.dart';

/// Root screen with bottom navigation. Handles Android back navigation:
/// back on a secondary tab returns to Home; back on Home either exits
/// directly or asks for confirmation, depending on the user's setting.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    // Ads (and the consent form) start only after onboarding is complete and
    // the main UI is visible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.initialize();
    });
  }

  void selectTab(int i) => setState(() => _index = i);

  Future<void> _handleBack() async {
    if (_index != 0) {
      setState(() => _index = 0);
      return;
    }
    final settings = context.services.settings;
    if (!settings.confirmExit) {
      await SystemNavigator.pop();
      return;
    }
    if (_dialogOpen) return; // never stack dialogs
    _dialogOpen = true;
    final l = context.l10n;
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: Text(l.exitTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.exit),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (exit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // canPop is always false here: we decide in the callback whether to
    // switch tab, confirm, or exit. Pushed routes above this one handle
    // their own back navigation and never reach this scope.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeTab(onOpenTab: selectTab),
            const CalculatorsTab(),
            const PlannerTab(),
            const SettingsScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: selectTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calculate_outlined),
              selectedIcon: const Icon(Icons.calculate_rounded),
              label: l.navCalculators,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights_rounded),
              label: l.navPlanner,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
