import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/cost_of_living.dart';
import '../../../domain/emirate_compare.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/charts.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});
  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late final NumberFields f = NumberFields(_recalc);
  final List<Emirate> _selected = [Emirate.dubai, Emirate.abuDhabi, Emirate.sharjah];
  HouseholdType _household = HouseholdType.single;
  Accommodation _accommodation = Accommodation.oneBed;
  EmirateComparisonResult? _r;
  ValidationException? _e;
  bool _used = false;

  @override
  void initState() {
    super.initState();
    for (final e in Emirate.values) {
      _fill(e);
    }
    _recalc();
  }

  @override
  void dispose() {
    f.dispose();
    super.dispose();
  }

  String _key(Emirate e, CompareCategory c) => '${e.name}.${c.name}';

  void _fill(Emirate e) {
    final d = EmirateComparator.defaultsFor(
      e,
      household: Household.of(_household),
      accommodation: _accommodation,
    );
    for (final c in CompareCategory.values) {
      f.set(_key(e, c), d[c]);
    }
  }

  void _refillAll() {
    for (final e in Emirate.values) {
      _fill(e);
    }
    _recalc();
  }

  void _recalc() {
    setState(() {
      _r = null;
      _e = null;
      if (_selected.length < 2) return;
      try {
        _r = const EmirateComparator().compare({
          for (final e in _selected)
            e: {for (final c in CompareCategory.values) c: f.value(_key(e, c))},
        });
        _used = true;
      } on ValidationException catch (ex) {
        _e = ex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final r = _r;
    const colors = AppColors.chart;
    return ToolScaffold(
      title: l.toolCompare,
      used: _used,
      onReset: () {
        setState(() {
          _selected
            ..clear()
            ..addAll([Emirate.dubai, Emirate.abuDhabi, Emirate.sharjah]);
          _household = HouseholdType.single;
          _accommodation = Accommodation.oneBed;
        });
        _refillAll();
      },
      children: [
        SectionCard(
          title: l.selectEmirates,
          subtitle: l.selectEmiratesHint,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in Emirate.values)
                FilterChip(
                  label: Text(l.emirateLabel(e)),
                  selected: _selected.contains(e),
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selected.add(e);
                      } else {
                        _selected.remove(e);
                      }
                    });
                    _recalc();
                  },
                ),
            ],
          ),
        ),
        SectionCard(
          title: l.assumptions,
          child: FieldColumn(children: [
            FieldRow(children: [
              LabeledDropdown<HouseholdType>(
                label: l.household,
                value: _household,
                items: HouseholdType.values.where((h) => h != HouseholdType.custom).toList(),
                itemLabel: l.householdLabel,
                onChanged: (v) {
                  _household = v;
                  _refillAll();
                },
              ),
              LabeledDropdown<Accommodation>(
                label: l.accommodation,
                value: _accommodation,
                items: Accommodation.values,
                itemLabel: l.accommodationLabel,
                onChanged: (v) {
                  _accommodation = v;
                  _refillAll();
                },
              ),
            ]),
            Text(l.compareAssumptionText, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ]),
        ),
        if (_selected.length < 2) EmptyResult(text: l.selectAtLeastTwo),
        if (_e != null) ErrorBanner(message: issueText(l, _e!.issue)),
        if (r != null) ...[
          SectionCard(
            title: l.monthlyTotalByEmirate,
            child: Column(
              children: [
                StackedBarChart(
                  labels: [for (final row in r.rows) l.emirateLabel(row.emirate)],
                  values: [
                    for (final row in r.rows)
                      [for (final c in CompareCategory.values) row.values[c]!],
                  ],
                  colors: colors,
                  highlight: r.lowestIndex,
                  formatValue: (v) => fm.number(v, decimals: 0),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var k = 0; k < CompareCategory.values.length; k++)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[k], borderRadius: BorderRadius.circular(3))),
                        const SizedBox(width: 5),
                        Text(l.compareCategoryLabel(CompareCategory.values[k]), style: context.text.labelSmall),
                      ]),
                  ],
                ),
              ],
            ),
          ),
          NoteCard(
            tone: NoteTone.success,
            text: l.compareConclusion(
              l.emirateLabel(r.rows[r.lowestIndex].emirate),
              fm.aed(r.rows[r.lowestIndex].total),
              l.emirateLabel(r.rows[r.highestIndex].emirate),
              fm.aed(r.spread),
            ),
          ),
          SectionCard(
            title: l.comparisonTable,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                horizontalMargin: 0,
                columns: [
                  DataColumn(label: Text(l.item)),
                  for (final row in r.rows)
                    DataColumn(label: Text(l.emirateLabel(row.emirate)), numeric: true),
                ],
                rows: [
                  for (final c in CompareCategory.values)
                    DataRow(cells: [
                      DataCell(Text(l.compareCategoryLabel(c))),
                      for (final row in r.rows) DataCell(Text(fm.number(row.values[c]!, decimals: 0))),
                    ]),
                  DataRow(cells: [
                    DataCell(Text(l.total, style: const TextStyle(fontWeight: FontWeight.w800))),
                    for (final row in r.rows)
                      DataCell(Text(fm.number(row.total, decimals: 0),
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  ]),
                ],
              ),
            ),
          ),
          ResultActions(
            report: ResultReport(
              tool: ToolKind.emirateCompare,
              title: l.toolCompare,
              headline: l.compareConclusion(
                l.emirateLabel(r.rows[r.lowestIndex].emirate),
                fm.aed(r.rows[r.lowestIndex].total),
                l.emirateLabel(r.rows[r.highestIndex].emirate),
                fm.aed(r.spread),
              ),
              summary: [
                for (final row in r.rows) '${l.emirateLabel(row.emirate)}: ${fm.aed(row.total)} / ${l.month}',
              ],
              details: [
                for (final row in r.rows) ...[
                  l.emirateLabel(row.emirate),
                  for (final c in CompareCategory.values)
                    '  ${l.compareCategoryLabel(c)}: ${fm.aed(row.values[c]!)}',
                ],
                l.compareAssumptionText,
              ],
            ),
          ),
        ],
        for (final e in _selected)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              shape: const Border(),
              title: Text(l.editFiguresFor(l.emirateLabel(e)), style: context.text.titleSmall),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                FieldColumn(children: [
                  for (final c in CompareCategory.values)
                    AmountField(
                      controller: f[_key(e, c)],
                      label: l.compareCategoryLabel(c),
                      estimate: true,
                      errorText: _e?.field == _key(e, c) ? issueText(l, _e!.issue) : null,
                    ),
                ]),
              ],
            ),
          ),
        const DisclaimerCard(),
      ],
    );
  }
}
