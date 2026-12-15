import 'package:material_ui/material_ui.dart';

import '../../app_scope.dart';
import '../../data/repositories.dart';
import '../../services/ads_service.dart';
import '../../services/links_service.dart';
import 'banner_ad_slot.dart';

/// Common frame for every calculator: app bar with reset, scrollable body,
/// banner ad below the content, and an interstitial opportunity on exit.
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({
    super.key,
    required this.title,
    required this.children,
    this.used = false,
    this.onReset,
    this.actions = const [],
    this.showBanner = true,
    this.floatingActionButton,
  });

  final String title;
  final List<Widget> children;

  /// Whether the user has produced a result on this screen.
  final bool used;
  final VoidCallback? onReset;
  final List<Widget> actions;
  final bool showBanner;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) AdsService.instance.onToolExit(used: used);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            ...actions,
            if (onReset != null)
              IconButton(
                tooltip: l.reset,
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: l.resetTitle,
                    message: l.resetMessage,
                    confirm: l.reset,
                  );
                  if (ok) onReset!();
                },
              ),
          ],
        ),
        floatingActionButton: floatingActionButton,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < children.length; i++) ...[
                        if (i > 0) const SizedBox(height: 14),
                        children[i],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: showBanner ? const BannerAdSlot() : null,
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
  bool destructive = true,
}) async {
  final l = context.l10n;
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(64, 44),
                )
              : FilledButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// A shareable/saveable description of a result.
class ResultReport {
  const ResultReport({
    required this.tool,
    required this.title,
    required this.headline,
    required this.summary,
    this.details = const [],
  });

  final ToolKind tool;
  final String title;

  /// One-line main result, e.g. "Estimated gratuity: AED 25,000.00".
  final String headline;

  /// Key lines included in the free summary.
  final List<String> summary;

  /// Extra lines (full breakdown, assumptions) for the detailed report.
  final List<String> details;
}

class ResultActions extends StatelessWidget {
  const ResultActions({super.key, required this.report});
  final ResultReport? report;

  String _text(BuildContext context, ResultReport r, {required bool detailed}) {
    final l = context.l10n;
    final b = StringBuffer()
      ..writeln('${l.appName} - ${r.title}')
      ..writeln(context.fmt.date(DateTime.now()))
      ..writeln()
      ..writeln(r.headline)
      ..writeln();
    for (final s in r.summary) {
      b.writeln(s);
    }
    if (detailed && r.details.isNotEmpty) {
      b
        ..writeln()
        ..writeln(l.detailedBreakdown)
        ..writeln('----------');
      for (final s in r.details) {
        b.writeln(s);
      }
    }
    b
      ..writeln()
      ..writeln(l.disclaimerText);
    return b.toString();
  }

  Future<void> _save(BuildContext context, ResultReport r) async {
    final l = context.l10n;
    final controller = TextEditingController(text: r.title);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.saveResult),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(labelText: l.name),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !context.mounted) return;
    await context.services.saved.add(SavedCalculation(
      id: newId(),
      tool: r.tool,
      title: name.isEmpty ? r.title : name,
      createdAt: DateTime.now(),
      headline: r.headline,
      lines: [...r.summary, if (r.details.isNotEmpty) '', ...r.details],
    ));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.savedConfirmation)));
    }
  }

  Future<void> _detailed(BuildContext context, ResultReport r) async {
    final l = context.l10n;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.workspace_premium_rounded),
        title: Text(l.detailedReport),
        content: Text(l.detailedReportExplain),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.watchAndExport),
          ),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
    final earned = await AdsService.instance.showRewarded();
    if (!context.mounted) return;
    // null = no ad available: never block the user, export anyway.
    if (earned == false) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.rewardNotEarned)));
      return;
    }
    await LinksService.shareText(_text(context, r, detailed: true), subject: r.title);
  }

  @override
  Widget build(BuildContext context) {
    final r = report;
    if (r == null) return const SizedBox.shrink();
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _save(context, r),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(l.save),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => LinksService.shareText(
                    _text(context, r, detailed: false),
                    subject: r.title),
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(l.share),
              ),
            ),
          ],
        ),
        if (r.details.isNotEmpty) ...[
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => _detailed(context, r),
            icon: const Icon(Icons.description_outlined),
            label: Text(l.exportDetailedReport),
          ),
        ],
      ],
    );
  }
}
