import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/reference_data.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/visa.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/charts.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

class VisaScreen extends StatefulWidget {
  const VisaScreen({super.key});

  @override
  State<VisaScreen> createState() => _VisaScreenState();
}

class _VisaScreenState extends State<VisaScreen> {
  late final NumberFields f = NumberFields(_recalc);
  Emirate _emirate = Emirate.dubai;
  VisaCategory _category = VisaCategory.employment;
  VisaApplication _application = VisaApplication.newApplication;
  int _persons = 1;
  int _eidYears = 2;
  bool _insideUae = true;
  bool _insurance = true;
  bool _employerPays = true;
  VisaResult? _result;
  ValidationException? _error;
  bool _used = false;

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

  void _applyDefaults() {
    for (final e in VisaEstimates.perPerson.entries) {
      f.set(e.key.name, e.value);
    }
    _recalc();
  }

  bool get _multiPerson =>
      _category == VisaCategory.family || _category == VisaCategory.child;

  VisaInput get _input => VisaInput(
        category: _category,
        application: _application,
        persons: _multiPerson ? _persons : 1,
        eidValidityYears: _eidYears,
        insideUae: _insideUae,
        includeInsurance: _insurance,
        employerPays: _employerPays,
        unitCosts: {for (final i in VisaCostItem.values) i: f.value(i.name)},
      );

  void _recalc() {
    setState(() {
      _error = null;
      _result = null;
      try {
        _result = const VisaCalculator().calculate(_input);
        _used = true;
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
      tool: ToolKind.visa,
      title: '${l.toolVisa} - ${l.visaCategoryLabel(_category)}',
      headline: '${l.totalEstimatedCost}: ${fm.aed(r.total)}',
      summary: [
        '${l.emirate}: ${l.emirateLabel(_emirate)}',
        '${l.persons}: ${r.persons}',
        '${l.visaCosts}: ${fm.aed(r.visaCosts)}',
        '${l.eidCosts}: ${fm.aed(r.emiratesIdCosts)}',
        '${l.medicalCosts}: ${fm.aed(r.medicalCosts)}',
        '${l.otherAdminCosts}: ${fm.aed(r.otherCosts)}',
      ],
      details: [
        for (final line in r.lines)
          '${l.visaItemLabel(line.item)}: ${fm.aed(line.unitCost)} x ${line.quantity} = ${fm.aed(line.total)}',
        '${l.payableByYou}: ${fm.aed(r.payableByYou)}',
        l.visaEstimateWarning,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final r = _result;
    final items = VisaCalculator.itemsFor(_input);
    return ToolScaffold(
      title: l.toolVisa,
      used: _used,
      onReset: () {
        setState(() {
          _emirate = Emirate.dubai;
          _category = VisaCategory.employment;
          _application = VisaApplication.newApplication;
          _persons = 1;
          _eidYears = 2;
          _insideUae = true;
          _insurance = true;
          _employerPays = true;
        });
        _applyDefaults();
      },
      children: [
        NoteCard(tone: NoteTone.warning, title: l.estimatesOnly, text: l.visaEstimateWarning),
        SectionCard(
          title: l.applicationDetails,
          child: FieldColumn(children: [
            FieldRow(children: [
              LabeledDropdown<Emirate>(
                label: l.emirate,
                value: _emirate,
                items: Emirate.values,
                itemLabel: l.emirateLabel,
                onChanged: (v) => setState(() => _emirate = v),
              ),
              LabeledDropdown<VisaCategory>(
                label: l.visaCategory,
                value: _category,
                items: VisaCategory.values,
                itemLabel: l.visaCategoryLabel,
                onChanged: (v) {
                  _category = v;
                  if (v == VisaCategory.residenceRenewal) {
                    _application = VisaApplication.renewal;
                  }
                  _recalc();
                },
              ),
            ]),
            if (_category != VisaCategory.residenceRenewal &&
                _category != VisaCategory.emiratesIdRenewal)
              ChoiceChips<VisaApplication>(
                values: VisaApplication.values,
                selected: _application,
                label: (a) => a == VisaApplication.newApplication ? l.newApplication : l.renewal,
                onSelected: (v) {
                  _application = v;
                  _recalc();
                },
              ),
            if (_multiPerson)
              Stepper2(
                label: l.familyMembers,
                value: _persons,
                min: 1,
                max: 10,
                onChanged: (v) {
                  _persons = v;
                  _recalc();
                },
              ),
            Stepper2(
              label: l.eidValidityYears,
              value: _eidYears,
              min: 1,
              max: 10,
              onChanged: (v) {
                _eidYears = v;
                _recalc();
              },
            ),
            if (items.contains(VisaCostItem.entryPermit))
              SwitchRow(
                title: l.insideUae,
                subtitle: l.insideUaeHelper,
                value: _insideUae,
                onChanged: (v) {
                  _insideUae = v;
                  _recalc();
                },
              ),
            if (_category != VisaCategory.emiratesIdRenewal)
              SwitchRow(
                title: l.includeInsurance,
                subtitle: l.includeInsuranceHelper,
                value: _insurance,
                onChanged: (v) {
                  _insurance = v;
                  _recalc();
                },
              ),
            if (_category == VisaCategory.employment)
              SwitchRow(
                title: l.employerPays,
                subtitle: l.employerPaysHelper,
                value: _employerPays,
                onChanged: (v) {
                  _employerPays = v;
                  _recalc();
                },
              ),
          ]),
        ),
        SectionCard(
          title: l.costPerPerson,
          subtitle: l.estimatesEditable,
          child: FieldColumn(children: [
            for (final item in items)
              AmountField(
                controller: f[item.name],
                label: l.visaItemLabel(item),
                estimate: true,
                helper: item == VisaCostItem.emiratesIdPerYear ? l.eidPerYearHelper : null,
                errorText: _error?.field == item.name ? issueText(l, _error!.issue) : null,
              ),
          ]),
        ),
        if (_error != null && !VisaCostItem.values.any((i) => i.name == _error!.field))
          ErrorBanner(message: issueText(l, _error!.issue)),
        if (r != null) ...[
          HeroResult(
            label: l.totalEstimatedCost,
            value: r.total,
            caption: r.persons > 1 ? '${l.perPerson}: ${fm.aed(r.perPerson)}' : null,
            chips: [
              l.visaCategoryLabel(_category),
              '${l.payableByYou}: ${fm.aed(r.payableByYou, decimals: 0)}',
            ],
          ),
          SectionCard(
            title: l.costSplit,
            child: DonutChart(
              segments: [
                ChartSegment(l.visaCosts, r.visaCosts, AppColors.chart[0]),
                ChartSegment(l.eidCosts, r.emiratesIdCosts, AppColors.chart[1]),
                ChartSegment(l.medicalCosts, r.medicalCosts, AppColors.chart[2]),
                ChartSegment(l.otherAdminCosts, r.otherCosts, AppColors.chart[3]),
              ],
              center: Text(fm.number(r.total, decimals: 0), style: context.text.titleMedium),
            ),
          ),
          BreakdownCard(
            title: l.calculationBreakdown,
            rows: [
              for (final line in r.lines)
                KeyValueRow(
                  l.visaItemLabel(line.item),
                  fm.aed(line.total),
                  hint: '${fm.aed(line.unitCost)} x ${line.quantity}',
                ),
              KeyValueRow(l.totalEstimatedCost, fm.aed(r.total), emphasis: true),
              if (r.payableByYou != r.total)
                KeyValueRow(l.payableByYou, fm.aed(r.payableByYou), emphasis: true,
                    color: FinanceColors.of(context).positive),
            ],
          ),
          if (_category == VisaCategory.employment) NoteCard(text: l.employerPaysNote),
          if (_category == VisaCategory.domesticWorker) NoteCard(text: l.domesticWorkerNote),
          if (_category == VisaCategory.child) NoteCard(text: l.childMedicalNote),
          ResultActions(report: _report()),
        ],
        SectionCard(
          title: l.verifyOfficialFees,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (name, url) in ReferenceData.officialSources.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('$name\n$url', style: context.text.bodySmall),
                ),
            ],
          ),
        ),
        DisclaimerCard(extra: l.feesEstimateNote(ReferenceData.lastReviewed)),
      ],
    );
  }
}
