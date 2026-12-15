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
import '../planner/job_offers_screen.dart';

/// Builds the salary input form; shared by the salary calculator and the
/// job-offer editor.
class SalaryForm extends StatelessWidget {
  const SalaryForm({
    super.key,
    required this.fields,
    required this.pensionMode,
    required this.onPensionMode,
    this.error,
  });

  final NumberFields fields;
  final PensionMode pensionMode;
  final ValueChanged<PensionMode> onPensionMode;
  final ValidationException? error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? err(String k) =>
        error?.field == k ? issueText(l, error!.issue) : null;
    return FieldColumn(children: [
      AmountField(
        controller: fields['basic'],
        label: l.basicSalary,
        helper: l.basicSalaryHelper,
        errorText: err('basic'),
      ),
      FieldRow(children: [
        AmountField(controller: fields['housing'], label: l.housingAllowance, errorText: err('housing')),
        AmountField(controller: fields['transport'], label: l.transportAllowance, errorText: err('transport')),
      ]),
      FieldRow(children: [
        AmountField(controller: fields['food'], label: l.foodAllowance, errorText: err('food')),
        AmountField(controller: fields['other'], label: l.otherAllowances, errorText: err('otherAllowances')),
      ]),
      AmountField(
        controller: fields['deductions'],
        label: l.otherDeductions,
        helper: l.deductionsHelper,
        errorText: err('otherDeductions'),
      ),
      LabeledDropdown<PensionMode>(
        label: l.pensionContribution,
        value: pensionMode,
        items: PensionMode.values,
        itemLabel: (m) => switch (m) {
          PensionMode.none => l.pensionNone,
          PensionMode.percentOfBasic => l.pensionPercent,
          PensionMode.fixedAmount => l.pensionFixed,
        },
        onChanged: onPensionMode,
      ),
      if (pensionMode != PensionMode.none)
        AmountField(
          controller: fields['pension'],
          label: pensionMode == PensionMode.percentOfBasic ? l.pensionRate : l.pensionAmount,
          isPercent: pensionMode == PensionMode.percentOfBasic,
          helper: l.pensionHelper,
          errorText: err('pensionValue'),
        ),
    ]);
  }

  static SalaryInput readInput(NumberFields f, PensionMode mode) => SalaryInput(
        basic: f.value('basic'),
        housing: f.value('housing'),
        transport: f.value('transport'),
        food: f.value('food'),
        otherAllowances: f.value('other'),
        otherDeductions: f.value('deductions'),
        pensionMode: mode,
        pensionValue: f.value('pension'),
      );

  static void writeInput(NumberFields f, SalaryInput s) {
    f.set('basic', s.basic);
    f.set('housing', s.housing);
    f.set('transport', s.transport);
    f.set('food', s.food);
    f.set('other', s.otherAllowances);
    f.set('deductions', s.otherDeductions);
    f.set('pension', s.pensionValue);
  }
}

class SalaryScreen extends StatefulWidget {
  const SalaryScreen({super.key});

  @override
  State<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends State<SalaryScreen> {
  late final NumberFields f = NumberFields(_recalc);
  PensionMode _pension = PensionMode.none;
  SalaryResult? _result;
  ValidationException? _error;
  bool _used = false;

  @override
  void dispose() {
    f.dispose();
    super.dispose();
  }

  void _recalc() {
    setState(() {
      _result = null;
      _error = null;
      if (f.value('basic') == null) return;
      try {
        _result = const SalaryCalculator().calculate(SalaryForm.readInput(f, _pension));
        _used = true;
      } on ValidationException catch (e) {
        _error = e;
      }
    });
  }

  Future<void> _saveAsOffer() async {
    final l = context.l10n;
    final input = SalaryForm.readInput(f, _pension);
    final name = await _askName(context, l.offerDefaultName(context.services.offers.all.length + 1));
    if (name == null || !mounted) return;
    await context.services.offers.save(JobOffer(id: newId(), name: name, salary: input));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l.offerSaved),
      action: SnackBarAction(
        label: l.compare,
        onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const JobOffersScreen())),
      ),
    ));
  }

  ResultReport? _report() {
    final r = _result;
    if (r == null) return null;
    final l = context.l10n;
    final fm = context.fmt;
    return ResultReport(
      tool: ToolKind.salary,
      title: l.toolSalary,
      headline: '${l.takeHomeMonthly}: ${fm.aed(r.net)}',
      summary: [
        '${l.grossMonthly}: ${fm.aed(r.gross)}',
        '${l.annualGross}: ${fm.aed(r.annualGross)}',
        '${l.annualNet}: ${fm.aed(r.annualNet)}',
      ],
      details: [
        '${l.basicSalary}: ${fm.aed(r.basic)} (${fm.percent(r.basicPct)})',
        '${l.totalAllowances}: ${fm.aed(r.allowances)} (${fm.percent(r.allowancesPct)})',
        '${l.pensionContribution}: ${fm.aed(r.pension)}',
        '${l.otherDeductions}: ${fm.aed(r.otherDeductions)}',
        '${l.totalDeductions}: ${fm.aed(r.totalDeductions)}',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final fc = FinanceColors.of(context);
    final r = _result;
    return ToolScaffold(
      title: l.toolSalary,
      used: _used,
      onReset: () {
        f.clear();
        setState(() => _pension = PensionMode.none);
      },
      actions: [
        IconButton(
          tooltip: l.toolOffers,
          icon: const Icon(Icons.compare_arrows_rounded),
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const JobOffersScreen())),
        ),
      ],
      children: [
        SectionCard(
          title: l.monthlyPackage,
          child: SalaryForm(
            fields: f,
            pensionMode: _pension,
            error: _error,
            onPensionMode: (m) {
              _pension = m;
              _recalc();
            },
          ),
        ),
        if (_error != null && !{'basic', 'housing', 'transport', 'food', 'otherAllowances', 'otherDeductions', 'pensionValue'}.contains(_error!.field))
          ErrorBanner(message: issueText(l, _error!.issue)),
        if (r == null && _error == null) EmptyResult(text: l.salaryEmpty),
        if (r != null) ...[
          HeroResult(
            label: l.takeHomeMonthly,
            value: r.net,
            negative: r.net < 0,
            caption: l.salaryNoTaxNote,
            chips: ['${l.grossMonthly}: ${fm.aed(r.gross)}'],
          ),
          StatGrid(tiles: [
            StatTile(label: l.annualGross, value: fm.aed(r.annualGross), icon: Icons.trending_up_rounded),
            StatTile(label: l.annualNet, value: fm.aed(r.annualNet), icon: Icons.account_balance_wallet_outlined),
            StatTile(label: l.basicShare, value: fm.percent(r.basicPct), icon: Icons.pie_chart_outline_rounded),
            StatTile(label: l.allowancesShare, value: fm.percent(r.allowancesPct), icon: Icons.donut_small_outlined),
          ]),
          SectionCard(
            title: l.salaryComposition,
            child: DonutChart(
              segments: [
                ChartSegment(l.basicSalary, r.basic, AppColors.chart[0]),
                ChartSegment(l.housingAllowance, f.value('housing') ?? 0, AppColors.chart[1]),
                ChartSegment(l.transportAllowance, f.value('transport') ?? 0, AppColors.chart[2]),
                ChartSegment(l.foodAllowance, f.value('food') ?? 0, AppColors.chart[3]),
                ChartSegment(l.otherAllowances, f.value('other') ?? 0, AppColors.chart[4]),
              ],
              center: Text(fm.number(r.gross, decimals: 0), style: context.text.titleMedium),
            ),
          ),
          BreakdownCard(
            title: l.calculationBreakdown,
            rows: [
              KeyValueRow(l.basicSalary, fm.aed(r.basic)),
              KeyValueRow(l.totalAllowances, fm.aed(r.allowances)),
              KeyValueRow(l.grossMonthly, fm.aed(r.gross), emphasis: true),
              KeyValueRow(l.pensionContribution, '-${fm.aed(r.pension)}', color: fc.negative),
              KeyValueRow(l.otherDeductions, '-${fm.aed(r.otherDeductions)}', color: fc.negative),
              KeyValueRow(l.takeHomeMonthly, fm.aed(r.net), emphasis: true, color: fc.positive),
            ],
          ),
          ResultActions(report: _report()),
          OutlinedButton.icon(
            onPressed: _saveAsOffer,
            icon: const Icon(Icons.work_outline_rounded),
            label: Text(l.saveAsJobOffer),
          ),
        ],
        NoteCard(text: l.salaryAssumptions),
        const DisclaimerCard(),
      ],
    );
  }
}

Future<String?> _askName(BuildContext context, String initial) async {
  final l = context.l10n;
  final c = TextEditingController(text: initial);
  final r = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.offerName),
      content: TextField(
        controller: c,
        autofocus: true,
        maxLength: 40,
        decoration: InputDecoration(labelText: l.name),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(ctx, c.text.trim().isEmpty ? initial : c.text.trim()),
          child: Text(l.save),
        ),
      ],
    ),
  );
  c.dispose();
  return r;
}
