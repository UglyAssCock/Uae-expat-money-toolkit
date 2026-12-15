import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../tool_registry.dart';
import '../../widgets/cards.dart';
import 'calculators_tab.dart';

class PlannerTab extends StatelessWidget {
  const PlannerTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TabHeader(title: l.toolPlanner, subtitle: l.plannerSubtitle),
          Text(l.budgetAndSavings, style: context.text.titleMedium),
          const SizedBox(height: 10),
          const ToolList(ids: [
            ToolId.budget,
            ToolId.emergency,
            ToolId.savings,
          ]),
          const SizedBox(height: 20),
          Text(l.moneyAndCareer, style: context.text.titleMedium),
          const SizedBox(height: 10),
          const ToolList(ids: [
            ToolId.remittance,
            ToolId.offers,
            ToolId.first30,
          ]),
          const SizedBox(height: 20),
          Text(l.importantDates, style: context.text.titleMedium),
          const SizedBox(height: 10),
          const ToolList(ids: [ToolId.reminders]),
          const SizedBox(height: 16),
          NoteCard(text: l.plannerPrivacyNote),
        ],
      ),
    );
  }
}
