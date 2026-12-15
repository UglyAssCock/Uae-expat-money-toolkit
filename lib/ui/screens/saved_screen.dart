import 'package:material_ui/material_ui.dart';

import '../../app_scope.dart';
import '../../data/repositories.dart';
import '../../services/links_service.dart';
import '../labels.dart';
import '../widgets/cards.dart';
import '../widgets/tool_scaffold.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final repo = context.services.saved;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final items = repo.all;
        return Scaffold(
          appBar: AppBar(title: Text(l.savedResults)),
          body: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: EmptyResult(text: l.savedEmpty),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _SavedTile(item: items[i]),
                ),
        );
      },
    );
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({required this.item});
  final SavedCalculation item;

  String _text(BuildContext context) {
    final l = context.l10n;
    return [
      '${l.appName} - ${item.title}',
      context.fmt.date(item.createdAt),
      '',
      item.headline,
      '',
      ...item.lines,
      '',
      l.disclaimerText,
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        title: Text(item.title, style: context.text.titleSmall),
        subtitle: Text('${l.toolLabel(item.tool)} - ${context.fmt.date(item.createdAt)}\n${item.headline}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in item.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(line, style: context.text.bodySmall),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () async {
                  final ok = await confirmDialog(context,
                      title: l.deleteSaved, message: l.deleteSavedMessage, confirm: l.delete);
                  if (ok && context.mounted) await context.services.saved.delete(item.id);
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l.delete),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
                onPressed: () => LinksService.shareText(_text(context), subject: item.title),
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(l.share),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
