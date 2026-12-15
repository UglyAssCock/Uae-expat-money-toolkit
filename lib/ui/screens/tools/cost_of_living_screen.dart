import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/reference_data.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/cost_of_living.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/charts.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

class CostOfLivingScreen extends StatefulWidget {
  const CostOfLivingScreen({super.key});

  @override
  State<CostOfLivingScreen> createState() => _CostOfLivingScreenState();
}

class _CostOfLivingScreenState extends State<CostOfLivingScreen> {
  late final NumberFields f = NumberFields(_recalc);
  Emirate _emirate = Emirate.dubai;
  HouseholdType _householdType = HouseholdType.single;
  int _adults = 1;
  int _children = 0;
  Accommodation _accommodation = Accommodation.oneBed;
  LivingStandard _standard = LivingStandard.comfortable;
  CostOfLivingResult? _result;
  ValidationException? _error;
  bool _used = false;

  static const _groups = CostGroup.values;

  @override
  void initState() {
    super.initState();
    _applyDefaults();
  }

  @override
  void dispose() {
    f.dispose();
    super.dispose();
  }

  Household get _household =>
      Household.of(_householdType, adults: _adults, children: _children);

  void _applyDefaults() {
    final d = CostOfLivingPresets.defaults(
      emirate: _emirate,
      household: _household,
      accommodation: _accommodation,
      standard: _standard,
    );
    for (final e in d.entries) {
      f.set(e.key.name, e.value);
    }
    _recalc();
  }

  void _recalc() {
    setState(() {
      _error = null;
      _result = null;
      try {
        _result = const CostOfLivingCalculator().calculate(
          {for (final i in CostItem.values) i: f.value(i.name)},
          f.value('income'),
        );
        if (f.value('income') != null) _used = true;
      } on ValidationException catch (e) {
        _error = e;
      }
    });
  }

  ResultReport? _report() {
    final r = _result;
    if (r == null) return null;
    final l = context.l10n;
    final fm = context.fmt;
    return ResultReport(
      tool: ToolKind.costOfLiving,
      title: '${l.toolCostOfLiving} - ${l.emirateLabel(_emirate)}',
      headline: '${l.monthlyExpenses}: ${fm.aed(r.monthlyTotal)}',
      summary: [
        '${l.household}: ${l.householdLabel(_householdType)} (${_household.adults} + ${_household.children})',
        '${l.accommodation}: ${l.accommodationLabel(_accommodation)}',
        '${l.livingStandard}: ${l.standardLabel(_standard)}',
        '${l.annualExpenses}: ${fm.aed(r.annualTotal)}',
        if (r.income > 0) '${l.remainingSalary}: ${fm.aed(r.remaining)}',
        if (r.income > 0) '${l.savingsRate}: ${fm.percent(r.savingsPct)}',
      ],
      details: [
        for (final g in _groups) '${l.costGroupLabel(g)}: ${fm.aed(r.byGroup[g]!)}',
        '',
        for (final i in CostItem.values)
          if ((f.value(i.name) ?? 0) > 0) '${l.costItemLabel(i)}: ${fm.aed(f.value(i.name)!)}',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final fc = FinanceColors.of(context);
    final r = _result;
    final hasChildren = _household.children > 0;

    return ToolScaffold(
      title: l.toolCostOfLiving,
      used: _used,
      onReset: () {
        f['income'].clear();
        setState(() {
          _emirate = Emirate.dubai;
          _householdType = HouseholdType.single;
          _adults = 1;
          _children = 0;
          _accommodation = Accommodation.oneBed;
          _standard = LivingStandard.comfortable;
        });
        _applyDefaults();
      },
      children: [
        SectionCard(
          title: l.yourProfile,
          child: FieldColumn(children: [
            AmountField(
              controller: f['income'],
              label: l.monthlyNetIncome,
              helper: l.monthlyNetIncomeHelper,
              errorText: _error?.field == 'income' ? issueText(l, _error!.issue) : null,
            ),
            LabeledDropdown<Emirate>(
              label: l.emirate,
              value: _emirate,
              items: Emirate.values,
              itemLabel: l.emirateLabel,
              onChanged: (v) {
                _emirate = v;
                _applyDefaults();
              },
            ),
            LabeledDropdown<HouseholdType>(
              label: l.household,
              value: _householdType,
              items: HouseholdType.values,
              itemLabel: l.householdLabel,
              onChanged: (v) {
                _householdType = v;
                _applyDefaults();
              },
            ),
            if (_householdType == HouseholdType.custom) ...[
              Stepper2(
                label: l.adults,
                value: _adults,
                min: 1,
                max: 10,
                onChanged: (v) {
                  _adults = v;
                  _applyDefaults();
                },
              ),
              Stepper2(
                label: l.children,
                value: _children,
                min: 0,
                max: 10,
                onChanged: (v) {
                  _children = v;
                  _applyDefaults();
                },
              ),
            ],
            LabeledDropdown<Accommodation>(
              label: l.accommodation,
              value: _accommodation,
              items: Accommodation.values,
              itemLabel: l.accommodationLabel,
              onChanged: (v) {
                _accommodation = v;
                _applyDefaults();
              },
            ),
            Text(l.livingStandard, style: context.text.labelLarge),
            SegmentedButton<LivingStandard>(
              segments: [
                for (final s in LivingStandard.values)
                  ButtonSegment(value: s, label: Text(l.standardLabel(s))),
              ],
              selected: {_standard},
              showSelectedIcon: false,
              onSelectionChanged: (s) {
                _standard = s.first;
                _applyDefaults();
              },
            ),
            Text(l.presetsNote, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ]),
        ),
        for (final g in _groups)
          if (g != CostGroup.family || hasChildren)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                shape: const Border(),
                initiallyExpanded: g == CostGroup.housing,
                title: Text(l.costGroupLabel(g), style: context.text.titleSmall),
                subtitle: r == null ? null : Text(fm.aed(r.byGroup[g]!)),
                leading: Icon(_groupIcon(g), color: context.colors.primary),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  FieldColumn(children: [
                    for (final i in CostItem.values.where((i) => i.group == g))
                      AmountField(
                        controller: f[i.name],
                        label: l.costItemLabel(i),
                        estimate: true,
                        errorText: _error?.field == i.name ? issueText(l, _error!.issue) : null,
                      ),
                  ]),
                ],
              ),
            ),
        if (r != null) ...[
          HeroResult(
            label: l.monthlyExpenses,
            value: r.monthlyTotal,
            caption: '${l.annualExpenses}: ${fm.aed(r.annualTotal)}',
            chips: [l.emirateLabel(_emirate), l.standardLabel(_standard)],
          ),
          if (r.income > 0)
            StatGrid(tiles: [
              StatTile(
                label: l.remainingSalary,
                value: fm.aed(r.remaining),
                color: r.hasShortfall ? fc.negative : fc.positive,
                icon: Icons.account_balance_wallet_outlined,
              ),
              StatTile(
                label: l.savingsRate,
                value: fm.percent(r.savingsPct),
                color: r.hasShortfall ? fc.negative : fc.positive,
                icon: Icons.percent_rounded,
              ),
              StatTile(label: l.monthlySavings, value: fm.aed(r.monthlySavings), icon: Icons.savings_outlined),
              StatTile(label: l.annualSavings, value: fm.aed(r.annualSavings), icon: Icons.calendar_month_outlined),
            ]),
          if (r.hasShortfall)
            NoteCard(tone: NoteTone.warning, text: l.shortfallWarning(fm.aed(-r.remaining))),
          SectionCard(
            title: l.spendingByCategory,
            child: DonutChart(
              segments: [
                for (var k = 0; k < _groups.length; k++)
                  ChartSegment(l.costGroupLabel(_groups[k]), r.byGroup[_groups[k]]!, AppColors.chart[k]),
              ],
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.perMonth, style: context.text.labelSmall),
                  Text(fm.number(r.monthlyTotal, decimals: 0), style: context.text.titleMedium),
                ],
              ),
            ),
          ),
          ResultActions(report: _report()),
        ],
        NoteCard(text: l.colAssumptions),
        DisclaimerCard(extra: l.feesEstimateNote(ReferenceData.lastReviewed)),
      ],
    );
  }

  IconData _groupIcon(CostGroup g) => switch (g) {
        CostGroup.housing => Icons.home_outlined,
        CostGroup.food => Icons.restaurant_outlined,
        CostGroup.transport => Icons.directions_car_outlined,
        CostGroup.family => Icons.family_restroom_outlined,
        CostGroup.personal => Icons.person_outline_rounded,
      };
}
