import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'screens/planner/budget_screens.dart';
import 'screens/planner/first30_screen.dart';
import 'screens/planner/job_offers_screen.dart';
import 'screens/planner/reminders_screen.dart';
import 'screens/tools/compare_screen.dart';
import 'screens/tools/cost_of_living_screen.dart';
import 'screens/tools/gratuity_screen.dart';
import 'screens/tools/rent_screen.dart';
import 'screens/tools/salary_screen.dart';
import 'screens/tools/visa_screen.dart';

enum ToolId {
  gratuity,
  salary,
  rent,
  visa,
  costOfLiving,
  planner,
  first30,
  compare,
  savings,
  remittance,
  budget,
  emergency,
  offers,
  reminders,
}

class ToolInfo {
  const ToolInfo(this.id, this.icon, this.title, this.subtitle, this.builder);
  final ToolId id;
  final IconData icon;
  final String title;
  final String subtitle;

  /// Null for the planner, which is a tab rather than a pushed screen.
  final WidgetBuilder? builder;
}

ToolInfo toolInfo(AppLocalizations l, ToolId id) => switch (id) {
      ToolId.gratuity => ToolInfo(id, Icons.workspace_premium_outlined, l.toolGratuity, l.toolGratuityDesc,
          (_) => const GratuityScreen()),
      ToolId.salary => ToolInfo(id, Icons.payments_outlined, l.toolSalary, l.toolSalaryDesc,
          (_) => const SalaryScreen()),
      ToolId.rent => ToolInfo(id, Icons.apartment_outlined, l.toolRent, l.toolRentDesc,
          (_) => const RentScreen()),
      ToolId.visa => ToolInfo(id, Icons.badge_outlined, l.toolVisa, l.toolVisaDesc,
          (_) => const VisaScreen()),
      ToolId.costOfLiving => ToolInfo(id, Icons.shopping_basket_outlined, l.toolCostOfLiving,
          l.toolCostOfLivingDesc, (_) => const CostOfLivingScreen()),
      ToolId.planner => ToolInfo(id, Icons.insights_outlined, l.toolPlanner, l.toolPlannerDesc, null),
      ToolId.first30 => ToolInfo(id, Icons.flight_land_outlined, l.toolFirst30, l.toolFirst30Desc,
          (_) => const First30Screen()),
      ToolId.compare => ToolInfo(id, Icons.compare_outlined, l.toolCompare, l.toolCompareDesc,
          (_) => const CompareScreen()),
      ToolId.savings => ToolInfo(id, Icons.savings_outlined, l.toolSavings, l.toolSavingsDesc,
          (_) => const SavingsGoalScreen()),
      ToolId.remittance => ToolInfo(id, Icons.currency_exchange_rounded, l.toolRemittance,
          l.toolRemittanceDesc, (_) => const RemittanceScreen()),
      ToolId.budget => ToolInfo(id, Icons.account_balance_wallet_outlined, l.toolBudget, l.toolBudgetDesc,
          (_) => const BudgetScreen()),
      ToolId.emergency => ToolInfo(id, Icons.health_and_safety_outlined, l.toolEmergency,
          l.toolEmergencyDesc, (_) => const EmergencyFundScreen()),
      ToolId.offers => ToolInfo(id, Icons.compare_arrows_rounded, l.toolOffers, l.toolOffersDesc,
          (_) => const JobOffersScreen()),
      ToolId.reminders => ToolInfo(id, Icons.notifications_active_outlined, l.toolReminders,
          l.toolRemindersDesc, (_) => const RemindersScreen()),
    };
