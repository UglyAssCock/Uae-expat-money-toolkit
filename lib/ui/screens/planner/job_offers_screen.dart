import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/salary.dart';
import '../../widgets/cards.dart';
import '../../widgets/charts.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';
import '../tools/salary_screen.dart';

class JobOffersScreen extends StatelessWidget {
  const JobOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final fc = FinanceColors.of(context);
    final repo = context.services.offers;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final offers = repo.all;
        final cmp = OfferComparison.of(offers);
        final rows = cmp.rows;
        final report = rows.length < 2
            ? null
            : ResultReport(
                tool: ToolKind.jobOffers,
                title: l.toolOffers,
                headline: '${l.bestTakeHome}: ${rows[cmp.bestIndex].offer.name} (${fm.aed(rows[cmp.bestIndex].result.net)})',
                summary: [
                  for (final r in rows)
                    '${r.offer.name}: ${l.takeHomeMonthly} ${fm.aed(r.result.net)}, ${l.grossMonthly} ${fm.aed(r.result.gross)}',
                ],
                details: [
                  for (final r in rows) ...[
                    r.offer.name,
                    '  ${l.basicSalary}: ${fm.aed(r.result.basic)}',
                    '  ${l.totalAllowances}: ${fm.aed(r.result.allowances)}',
                    '  ${l.annualGross}: ${fm.aed(r.result.annualGross)}',
                    '  ${l.annualNet}: ${fm.aed(r.result.annualNet)}',
                    '  ${l.differenceVsBest}: ${fm.aed(r.netDiffFromBest)}',
                  ],
                ],
              );
        return ToolScaffold(
          title: l.toolOffers,
          used: rows.length >= 2,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OfferEditorScreen())),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.addOffer),
          ),
          children: [
            NoteCard(text: l.offersIntro),
            if (offers.isEmpty) EmptyResult(text: l.offersEmpty),
            for (final o in offers)
              _OfferTile(
                offer: o,
                row: rows.where((r) => r.offer.id == o.id).firstOrNull,
                best: rows.length >= 2 && rows[cmp.bestIndex].offer.id == o.id,
              ),
            if (rows.length >= 2) ...[
              SectionCard(
                title: l.takeHomeComparison,
                child: HorizontalBars(
                  items: [for (final r in rows) (r.offer.name, r.result.net)],
                  format: (v) => fm.aed(v, decimals: 0),
                  highlight: cmp.bestIndex,
                ),
              ),
              SectionCard(
                title: l.comparisonTable,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 0,
                    columns: [
                      DataColumn(label: Text(l.item)),
                      for (final r in rows)
                        DataColumn(label: Text(r.offer.name), numeric: true),
                    ],
                    rows: [
                      _row(l.totalSalary, rows, (r) => fm.aed(r.result.gross)),
                      _row(l.basicSalary, rows, (r) => fm.aed(r.result.basic)),
                      _row(l.totalAllowances, rows, (r) => fm.aed(r.result.allowances)),
                      _row(l.takeHomeMonthly, rows, (r) => fm.aed(r.result.net)),
                      _row(l.annualNet, rows, (r) => fm.aed(r.result.annualNet)),
                      DataRow(cells: [
                        DataCell(Text(l.differenceVsBest)),
                        for (final r in rows)
                          DataCell(Text(
                            r.netDiffFromBest == 0 ? l.best : fm.aed(r.netDiffFromBest),
                            style: TextStyle(
                              color: r.netDiffFromBest == 0 ? fc.positive : fc.negative,
                              fontWeight: FontWeight.w700,
                            ),
                          )),
                      ]),
                    ],
                  ),
                ),
              ),
              NoteCard(text: l.offersNote),
              ResultActions(report: report),
            ],
            const SizedBox(height: 60),
          ],
        );
      },
    );
  }

  DataRow _row(String label, List<OfferComparisonRow> rows,
          String Function(OfferComparisonRow) cell) =>
      DataRow(cells: [
        DataCell(Text(label)),
        for (final r in rows) DataCell(Text(cell(r))),
      ]);
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({required this.offer, required this.row, required this.best});
  final JobOffer offer;
  final OfferComparisonRow? row;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4, top: 4, bottom: 4),
        leading: CircleAvatar(
          backgroundColor: best ? AppColors.gold : context.colors.primaryContainer,
          foregroundColor: best ? Colors.black : context.colors.onPrimaryContainer,
          child: Icon(best ? Icons.emoji_events_outlined : Icons.work_outline_rounded),
        ),
        title: Text(offer.name, style: context.text.titleSmall),
        subtitle: Text(row == null
            ? l.offerIncomplete
            : '${l.takeHomeMonthly}: ${fm.aed(row!.result.net)}'),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OfferEditorScreen(offer: offer))),
        trailing: IconButton(
          tooltip: l.delete,
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            final ok = await confirmDialog(context,
                title: l.deleteOffer, message: l.deleteOfferMessage, confirm: l.delete);
            if (ok && context.mounted) await context.services.offers.delete(offer.id);
          },
        ),
      ),
    );
  }
}

class OfferEditorScreen extends StatefulWidget {
  const OfferEditorScreen({super.key, this.offer});
  final JobOffer? offer;

  @override
  State<OfferEditorScreen> createState() => _OfferEditorScreenState();
}

class _OfferEditorScreenState extends State<OfferEditorScreen> {
  late final NumberFields f = NumberFields(() => setState(() {}));
  late final TextEditingController _name;
  PensionMode _pension = PensionMode.none;
  ValidationException? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.offer?.name ?? '');
    final o = widget.offer;
    if (o != null) {
      SalaryForm.writeInput(f, o.salary);
      _pension = o.salary.pensionMode;
    }
  }

  @override
  void dispose() {
    f.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final input = SalaryForm.readInput(f, _pension);
    try {
      const SalaryCalculator().calculate(input);
    } on ValidationException catch (e) {
      setState(() => _error = e);
      return;
    }
    final repo = context.services.offers;
    final name = _name.text.trim().isEmpty
        ? l.offerDefaultName(repo.all.length + 1)
        : _name.text.trim();
    await repo.save(JobOffer(id: widget.offer?.id ?? newId(), name: name, salary: input));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(widget.offer == null ? l.addOffer : l.editOffer)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SectionCard(
            child: FieldColumn(children: [
              TextField(
                controller: _name,
                maxLength: 40,
                decoration: InputDecoration(labelText: l.offerName, hintText: l.offerNameHint),
              ),
              SalaryForm(
                fields: f,
                pensionMode: _pension,
                error: _error,
                onPensionMode: (m) => setState(() => _pension = m),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l.saveOffer),
          ),
        ],
      ),
    );
  }
}
