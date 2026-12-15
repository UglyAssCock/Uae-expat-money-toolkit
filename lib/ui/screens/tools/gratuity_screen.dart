import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../data/legal_rules.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/gratuity.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

class GratuityScreen extends StatefulWidget {
  const GratuityScreen({super.key});

  @override
  State<GratuityScreen> createState() => _GratuityScreenState();
}

class _GratuityScreenState extends State<GratuityScreen> {
  late final NumberFields f = NumberFields(_recalc);
  DateTime? _start;
  DateTime? _end = DateTime.now();
  DateTime? _joinDate;
  Jurisdiction _jurisdiction = Jurisdiction.federal;
  EmploymentType _type = EmploymentType.fullTime;
  DailyWageBasis _basis = DailyWageBasis.thirtyDays;
  bool _altScheme = false;
  bool _adgmScheme = false;

  GratuityResult? _result;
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
      if (f.value('basic') == null || _start == null) return;
      try {
        _result = const GratuityCalculator().calculate(GratuityInput(
          basicMonthly: f.value('basic'),
          start: _start,
          end: _end,
          jurisdiction: _jurisdiction,
          employmentType: _type,
          partTimePercent: f.value('partPct') ?? 100,
          unpaidAbsenceDays: (f.value('unpaid') ?? 0).round(),
          altSchemeCovered: _jurisdiction == Jurisdiction.federal && _altScheme,
          altSchemeJoinDate: _joinDate,
          adgmEmployerScheme: _adgmScheme,
          dailyWageBasis: _basis,
        ));
        _used = true;
      } on ValidationException catch (e) {
        _error = e;
      }
    });
  }

  void _reset() {
    f.clear();
    setState(() {
      _start = null;
      _end = DateTime.now();
      _joinDate = null;
      _jurisdiction = Jurisdiction.federal;
      _type = EmploymentType.fullTime;
      _basis = DailyWageBasis.thirtyDays;
      _altScheme = false;
      _adgmScheme = false;
      _result = null;
      _error = null;
    });
  }

  String? _err(String field) =>
      _error?.field == field ? issueText(context.l10n, _error!.issue) : null;

  String _years(double y) => context.fmt.number(y);

  ResultReport? _report() {
    final r = _result;
    if (r == null) return null;
    final l = context.l10n;
    final fm = context.fmt;
    return ResultReport(
      tool: ToolKind.gratuity,
      title: l.toolGratuity,
      headline: '${l.estimatedGratuity}: ${fm.aed(r.gratuity)}',
      summary: [
        '${l.jurisdiction}: ${l.jurisdictionLabel(_jurisdiction)}',
        '${l.servicePeriod}: ${l.periodText(r.period.years, r.period.months, r.period.days)}',
        '${l.basicSalary}: ${fm.aed(f.value('basic') ?? 0)}',
        if (r.schemeContributions > 0)
          '${l.schemeContributions}: ${fm.aed(r.schemeContributions)}',
      ],
      details: [
        '${l.countedServiceDays}: ${r.serviceDays}',
        '${l.dailyBasicWage}: ${fm.aed(r.dailyWage)}',
        '${l.firstFiveYears} (${_years(r.firstPeriodYears)} x 21): ${fm.aed(r.firstPeriodAmount)}',
        '${l.additionalYears} (${_years(r.additionalYears)} x 30): ${fm.aed(r.additionalAmount)}',
        if (r.cap != null) '${l.maximumLimit}: ${fm.aed(r.cap!)}',
        for (final n in r.notes) '- ${l.gratuityNoteLabel(n)}',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final r = _result;
    final source = switch (_jurisdiction) {
      Jurisdiction.federal => _altScheme
          ? '${FederalGratuityRules.source.name}; ${AlternativeSchemeRules.source.name}'
          : FederalGratuityRules.source.name,
      Jurisdiction.difc => DifcRules.source.name,
      Jurisdiction.adgm => AdgmRules.source.name,
    };
    final reviewed = switch (_jurisdiction) {
      Jurisdiction.federal => FederalGratuityRules.source.lastReviewed,
      Jurisdiction.difc => DifcRules.source.lastReviewed,
      Jurisdiction.adgm => AdgmRules.source.lastReviewed,
    };

    return ToolScaffold(
      title: l.toolGratuity,
      used: _used,
      onReset: _reset,
      children: [
        SectionCard(
          title: l.employmentDetails,
          child: FieldColumn(children: [
            ChoiceChips<Jurisdiction>(
              title: l.jurisdiction,
              values: Jurisdiction.values,
              selected: _jurisdiction,
              label: l.jurisdictionLabel,
              onSelected: (v) {
                _jurisdiction = v;
                _recalc();
              },
            ),
            AmountField(
              controller: f['basic'],
              label: l.basicMonthlySalary,
              helper: l.basicSalaryHelper,
              errorText: _err('basicMonthly'),
            ),
            FieldRow(children: [
              DateField(
                label: l.startDate,
                value: _start,
                lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                errorText: _err('start'),
                onChanged: (d) {
                  _start = d;
                  _recalc();
                },
              ),
              DateField(
                label: l.endDate,
                value: _end,
                errorText: _err('end'),
                onChanged: (d) {
                  _end = d;
                  _recalc();
                },
              ),
            ]),
            ChoiceChips<EmploymentType>(
              title: l.employmentType,
              values: EmploymentType.values,
              selected: _type,
              label: (t) => t == EmploymentType.fullTime ? l.fullTime : l.partTime,
              onSelected: (v) {
                _type = v;
                _recalc();
              },
            ),
            if (_type == EmploymentType.partTime)
              AmountField(
                controller: f['partPct'],
                label: l.partTimePercent,
                helper: l.partTimeHelper,
                isPercent: true,
                errorText: _err('partTimePercent'),
              ),
            AmountField(
              controller: f['unpaid'],
              label: l.unpaidAbsenceDays,
              helper: l.unpaidAbsenceHelper,
              suffix: l.daysUnit,
              integer: true,
              errorText: _err('unpaidAbsenceDays'),
            ),
            if (_jurisdiction == Jurisdiction.federal) ...[
              SwitchRow(
                title: l.altSchemeCovered,
                subtitle: l.altSchemeHelper,
                value: _altScheme,
                onChanged: (v) {
                  _altScheme = v;
                  _recalc();
                },
              ),
              if (_altScheme)
                DateField(
                  label: l.altSchemeJoinDate,
                  value: _joinDate,
                  errorText: _err('altSchemeJoinDate'),
                  onChanged: (d) {
                    _joinDate = d;
                    _recalc();
                  },
                ),
            ],
            if (_jurisdiction == Jurisdiction.adgm)
              SwitchRow(
                title: l.adgmSchemeToggle,
                subtitle: l.adgmSchemeHelper,
                value: _adgmScheme,
                onChanged: (v) {
                  _adgmScheme = v;
                  _recalc();
                },
              ),
            LabeledDropdown<DailyWageBasis>(
              label: l.dailyWageBasis,
              value: _basis,
              items: DailyWageBasis.values,
              itemLabel: (b) => b == DailyWageBasis.thirtyDays ? l.basis30 : l.basis365,
              onChanged: (v) {
                _basis = v;
                _recalc();
              },
            ),
          ]),
        ),
        if (_error != null && _err(_error!.field) == null)
          ErrorBanner(message: issueText(l, _error!.issue)),
        if (r == null && _error == null) EmptyResult(text: l.gratuityEmpty),
        if (r != null) ...[
          HeroResult(
            label: l.estimatedGratuity,
            value: r.gratuity,
            caption: r.eligible ? l.periodText(r.period.years, r.period.months, r.period.days) : l.gnNotEligible,
            chips: [
              l.jurisdictionLabel(_jurisdiction),
              '${l.dailyBasicWage}: ${fm.aed(r.dailyWage)}',
            ],
          ),
          if (r.schemeContributions > 0)
            StatGrid(tiles: [
              StatTile(
                label: l.schemeContributions,
                value: fm.aed(r.schemeContributions),
                icon: Icons.savings_outlined,
              ),
              StatTile(
                label: l.totalEstimatedBenefit,
                value: fm.aed(r.totalEstimatedBenefit),
                icon: Icons.account_balance_wallet_outlined,
              ),
            ]),
          BreakdownCard(
            title: l.calculationBreakdown,
            rows: [
              KeyValueRow(l.servicePeriod,
                  l.periodText(r.period.years, r.period.months, r.period.days)),
              KeyValueRow(l.countedServiceDays, '${r.serviceDays}'),
              KeyValueRow(l.serviceYears, _years(r.serviceYears)),
              KeyValueRow(l.dailyBasicWage, fm.aed(r.dailyWage),
                  hint: _basis == DailyWageBasis.thirtyDays ? l.basis30 : l.basis365),
              KeyValueRow(
                l.firstFiveYears,
                fm.aed(r.firstPeriodAmount),
                hint: l.yearsAtDays(_years(r.firstPeriodYears), 21),
              ),
              KeyValueRow(
                l.additionalYears,
                fm.aed(r.additionalAmount),
                hint: l.yearsAtDays(_years(r.additionalYears), 30),
              ),
              KeyValueRow(
                l.maximumLimit,
                r.cap == null ? l.noCap : fm.aed(r.cap!),
                hint: r.capApplied ? l.gnCapApplied : null,
              ),
              if (r.schemeContributions > 0)
                KeyValueRow(l.schemeContributions, fm.aed(r.schemeContributions),
                    hint: l.schemeYearsHint(_years(r.schemeYears))),
              KeyValueRow(l.estimatedGratuity, fm.aed(r.gratuity), emphasis: true),
            ],
          ),
          NotesList(
            title: l.importantNotes,
            notes: [for (final n in r.notes) l.gratuityNoteLabel(n)],
          ),
          ResultActions(report: _report()),
        ],
        NoteCard(
          title: l.legalSource,
          text: '$source\n${l.lastReviewed(reviewed)}',
        ),
        DisclaimerCard(extra: l.gratuityDisclaimer),
      ],
    );
  }
}
