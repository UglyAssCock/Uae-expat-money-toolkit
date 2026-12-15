import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../tool_registry.dart';
import '../saved_screen.dart';
import 'home_tab.dart';

/// Lists tools as tappable tiles.
class ToolList extends StatelessWidget {
  const ToolList({super.key, required this.ids});
  final List<ToolId> ids;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < ids.length; i++) ...[
            if (i > 0) const Divider(indent: 72),
            Builder(builder: (context) {
              final t = toolInfo(l, ids[i]);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(t.icon, color: context.colors.primary),
                ),
                title: Text(t.title, style: context.text.titleSmall),
                subtitle: Text(t.subtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => openTool(context, t),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.headlineMedium),
            const SizedBox(height: 4),
            Text(subtitle,
                style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
          ],
        ),
      );
}

class CalculatorsTab extends StatelessWidget {
  const CalculatorsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TabHeader(title: l.navCalculators, subtitle: l.calculatorsSubtitle),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: const Icon(Icons.bookmarks_outlined),
              title: Text(l.savedResults, style: context.text.titleSmall),
              subtitle: ListenableBuilder(
                listenable: context.services.saved,
                builder: (context, _) => Text(l.savedCount(context.services.saved.all.length)),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const SavedScreen())),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.coreCalculators, style: context.text.titleMedium),
          const SizedBox(height: 10),
          const ToolList(ids: [
            ToolId.gratuity,
            ToolId.salary,
            ToolId.rent,
            ToolId.visa,
            ToolId.costOfLiving,
          ]),
          const SizedBox(height: 20),
          Text(l.movingAndComparing, style: context.text.titleMedium),
          const SizedBox(height: 10),
          const ToolList(ids: [
            ToolId.first30,
            ToolId.compare,
            ToolId.offers,
            ToolId.remittance,
          ]),
        ],
      ),
    );
  }
}
