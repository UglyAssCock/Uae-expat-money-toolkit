import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/reference_data.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/rent.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/charts.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

class RentScreen extends StatefulWidget {
  const RentScreen({super.key});

  @override
  State<RentScreen> createState() => _RentScreenState();
}

class _RentScreenState extends State<RentScreen> {
  late final NumberFields f = NumberFields(_recalc);
  Emirate _emirate = Emirate.dubai;
  PropertyType _type = PropertyType.oneBed;
  int _cheques = 4;
  bool _vat = true;
  bool _showHelp = false;
  RentResult? _result;
  ValidationException? _error;
  bool _used = false;

  @override
  void initState() {
    super.initState();
    _applyDefaults(keepRent: false);
  }

  @override
  void dispose() {
    f.dispose();
    super.dispose();
  }

  /// Pre-fills editable estimates for the selected emirate and property type.
  /// Fees are never carried over from another emirate.
  void _applyDefaults({bool keepRent = true}) {
    final d = EmirateRentDefaults.of(_emirate);
    final rent = keepRent ? f.value('rent') : null;
    final villa = _type == PropertyType.villa;
    f.set('rent', rent ?? RentEstimates.of(_emirate, _type));
    final r = f.value('rent') ?? 0;
    f.set('deposit', (r * EmirateRentDefaults.securityDepositPct(_type) / 100).roundToDouble());
    f.set('commissionPct', EmirateRentDefaults.commissionPct(_type));
    f.set('registration', _type == PropertyType.shared ? 0 : d.registrationFee);
    f.set('muniPct', _type == PropertyType.shared ? 0 : d.municipalityFeePct);
    f.set('utilityDeposit', _type == PropertyType.shared ? 0 : (villa ? d.utilityDepositVilla : d.utilityDepositApartment));
    f.set('connection', _type == PropertyType.shared ? 0 : 150);
    f.set('utilities', villa ? 1200 : (_type == PropertyType.shared ? 200 : 450));
    f.set('cooling', villa || _type == PropertyType.shared ? 0 : 250);
    f.set('internet', _type == PropertyType.shared ? 0 : 360);
    f.set('parking', 0);
    f.set('moving', _type == PropertyType.shared ? 300 : (villa ? 4000 : 1500));
    f.set('other', 0);
  }

  void _recalc() {
    setState(() {
      _result = null;
      _error = null;
      if (f.value('rent') == null) return;
      try {
        _result = const RentCalculator().calculate(RentInput(
          annualRent: f.value('rent'),
          cheques: _cheques,
          securityDeposit: f.value('deposit'),
          commissionPct: f.value('commissionPct'),
          vatOnCommission: _vat,
          registrationFee: f.value('registration'),
          municipalityFeePct: f.value('muniPct'),
          utilityDeposit: f.value('utilityDeposit'),
          connectionFees: f.value('connection'),
          monthlyUtilities: f.value('utilities'),
          monthlyCooling: f.value('cooling'),
          monthlyInternet: f.value('internet'),
          monthlyParking: f.value('parking'),
          movingCost: f.value('moving'),
          otherOneTime: f.value('other'),
        ));
        _used = true;
      } on ValidationException catch (e) {
        _error = e;
      }
    });
  }

  String? _err(String k) => _error?.field == k ? issueText(context.l10n, _error!.issue) : null;

  ResultReport? _report() {
    final r = _result;
    if (r == null) return null;
    final l = context.l10n;
    final fm = context.fmt;
    return ResultReport(
      tool: ToolKind.rent,
      title: '${l.toolRent} - ${l.emirateLabel(_emirate)}',
      headline: '${l.initialCashRequired}: ${fm.aed(r.initialCash)}',
      summary: [
        '${l.propertyType}: ${l.propertyLabel(_type)}',
        '${l.annualRent}: ${fm.aed(r.annualRent)} (${l.chequesCount(_cheques)})',
        '${l.monthlyRentEquivalent}: ${fm.aed(r.monthlyRent)}',
        '${l.firstYearCost}: ${fm.aed(r.firstYearCost)}',
      ],
      details: [
        '${l.firstCheque}: ${fm.aed(r.chequeAmount)}',
        '${l.monthlyRecurring}: ${fm.aed(r.monthlyRecurring)}',
        '${l.oneTimeExpenses}: ${fm.aed(r.oneTimeExpenses)}',
        '${l.refundableDeposits}: ${fm.aed(r.refundableDeposits)}',
        '${l.nonRefundableFees}: ${fm.aed(r.nonRefundableFees)}',
        '${l.agencyCommission}: ${fm.aed(r.commission)} + ${l.vat} ${fm.aed(r.commissionVat)}',
        '${l.municipalityFee}: ${fm.aed(r.monthlyMunicipalityFee)} / ${l.month}',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final fc = FinanceColors.of(context);
    final d = EmirateRentDefaults.of(_emirate);
    final r = _result;
    final regName = l.registrationLabel(d.registration);
    final utilName = l.utilityLabel(d.utility);

    return ToolScaffold(
      title: l.toolRent,
      used: _used,
      onReset: () {
        setState(() {
          _emirate = Emirate.dubai;
          _type = PropertyType.oneBed;
          _cheques = 4;
          _vat = true;
        });
        _applyDefaults(keepRent: false);
      },
      children: [
        SectionCard(
          title: l.propertySection,
          child: FieldColumn(children: [
            FieldRow(children: [
              LabeledDropdown<Emirate>(
                label: l.emirate,
                value: _emirate,
                items: Emirate.values,
                itemLabel: l.emirateLabel,
                onChanged: (v) {
                  _emirate = v;
                  _applyDefaults(keepRent: false);
                },
              ),
              LabeledDropdown<PropertyType>(
                label: l.propertyType,
                value: _type,
                items: PropertyType.values,
                itemLabel: l.propertyLabel,
                onChanged: (v) {
                  _type = v;
                  _applyDefaults(keepRent: false);
                },
              ),
            ]),
            AmountField(
              controller: f['rent'],
              label: l.annualRent,
              helper: l.rentPrefillHelper,
              errorText: _err('annualRent'),
            ),
            Stepper2(
              label: l.numberOfCheques,
              value: _cheques,
              min: 1,
              max: 12,
              onChanged: (v) {
                _cheques = v;
                _recalc();
              },
            ),
          ]),
        ),
        SectionCard(
          title: l.moveInCosts,
          subtitle: l.estimatesEditable,
          child: FieldColumn(children: [
            AmountField(
              controller: f['deposit'],
              label: l.securityDeposit,
              helper: l.refundable,
              estimate: true,
              errorText: _err('securityDeposit'),
            ),
            AmountField(
              controller: f['commissionPct'],
              label: l.agencyCommission,
              isPercent: true,
              estimate: true,
              helper: l.commissionHelper,
              errorText: _err('commissionPct'),
            ),
            SwitchRow(
              title: l.vatOnCommission,
              value: _vat,
              onChanged: (v) {
                _vat = v;
                _recalc();
              },
            ),
            AmountField(
              controller: f['registration'],
              label: l.registrationFeeLabel(regName),
              helper: d.registrationFee == 0 ? l.enterQuotedAmount : l.estimateVerify,
              estimate: true,
              errorText: _err('registrationFee'),
            ),
            AmountField(
              controller: f['muniPct'],
              label: l.municipalityFeePct,
              isPercent: true,
              helper: l.municipalityHelper,
              estimate: true,
              errorText: _err('municipalityFeePct'),
            ),
            FieldRow(children: [
              AmountField(
                controller: f['utilityDeposit'],
                label: l.utilityDepositLabel(utilName),
                helper: l.refundable,
                estimate: true,
                errorText: _err('utilityDeposit'),
              ),
              AmountField(
                controller: f['connection'],
                label: l.connectionFees,
                helper: l.nonRefundable,
                estimate: true,
                errorText: _err('connectionFees'),
              ),
            ]),
            FieldRow(children: [
              AmountField(controller: f['moving'], label: l.movingCost, errorText: _err('movingCost')),
              AmountField(controller: f['other'], label: l.otherOneTime, errorText: _err('otherOneTime')),
            ]),
          ]),
        ),
        SectionCard(
          title: l.monthlyCosts,
          child: FieldColumn(children: [
            FieldRow(children: [
              AmountField(controller: f['utilities'], label: l.utilitiesBill(utilName), estimate: true, errorText: _err('monthlyUtilities')),
              AmountField(controller: f['cooling'], label: l.chillerCooling, estimate: true, errorText: _err('monthlyCooling')),
            ]),
            FieldRow(children: [
              AmountField(controller: f['internet'], label: l.ciInternet, estimate: true, errorText: _err('monthlyInternet')),
              AmountField(controller: f['parking'], label: l.ciParking, errorText: _err('monthlyParking')),
            ]),
          ]),
        ),
        if (_error != null && _err(_error!.field) == null)
          ErrorBanner(message: issueText(l, _error!.issue)),
        if (r == null && _error == null) EmptyResult(text: l.rentEmpty),
        if (r != null) ...[
          HeroResult(
            label: l.initialCashRequired,
            value: r.initialCash,
            caption: l.initialCashCaption,
            chips: [
              '${l.monthlyAllIn}: ${fm.aed(r.monthlyAllIn, decimals: 0)}',
              l.chequesCount(_cheques),
            ],
          ),
          StatGrid(tiles: [
            StatTile(label: l.monthlyRentEquivalent, value: fm.aed(r.monthlyRent), icon: Icons.home_outlined),
            StatTile(label: l.monthlyRecurring, value: fm.aed(r.monthlyRecurring), icon: Icons.bolt_outlined),
            StatTile(label: l.refundableDeposits, value: fm.aed(r.refundableDeposits), icon: Icons.lock_reset_rounded, color: fc.positive),
            StatTile(label: l.nonRefundableFees, value: fm.aed(r.nonRefundableFees), icon: Icons.receipt_long_outlined, color: fc.negative),
          ]),
          SectionCard(
            title: l.initialCashSplit,
            child: DonutChart(
              segments: [
                ChartSegment(l.firstCheque, r.chequeAmount, AppColors.chart[0]),
                ChartSegment(l.refundableDeposits, r.refundableDeposits, AppColors.chart[5]),
                ChartSegment(l.nonRefundableFees, r.nonRefundableFees, AppColors.chart[1]),
                ChartSegment(l.movingAndOther, r.oneTimeExpenses - r.nonRefundableFees, AppColors.chart[2]),
              ],
              center: Text(fm.number(r.initialCash, decimals: 0), style: context.text.titleMedium),
            ),
          ),
          BreakdownCard(
            title: l.calculationBreakdown,
            rows: [
              KeyValueRow(l.annualRent, fm.aed(r.annualRent)),
              KeyValueRow(l.firstCheque, fm.aed(r.chequeAmount)),
              KeyValueRow(l.agencyCommission, fm.aed(r.commission)),
              KeyValueRow(l.vat, fm.aed(r.commissionVat)),
              KeyValueRow(l.municipalityFee, '${fm.aed(r.monthlyMunicipalityFee)} / ${l.month}'),
              KeyValueRow(l.oneTimeExpenses, fm.aed(r.oneTimeExpenses)),
              KeyValueRow(l.refundableDeposits, fm.aed(r.refundableDeposits), color: fc.positive),
              KeyValueRow(l.initialCashRequired, fm.aed(r.initialCash), emphasis: true),
              KeyValueRow(l.firstYearCost, fm.aed(r.firstYearCost), emphasis: true,
                  hint: l.firstYearHint),
            ],
          ),
          ResultActions(report: _report()),
        ],
        Card(
          child: ExpansionTile(
            shape: const Border(),
            initiallyExpanded: _showHelp,
            onExpansionChanged: (v) => _showHelp = v,
            leading: const Icon(Icons.help_outline_rounded),
            title: Text(l.expenseExplanations, style: context.text.titleSmall),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final (t, b) in [
                (l.securityDeposit, l.explainDeposit),
                (l.agencyCommission, l.explainCommission),
                (regName, l.explainRegistration),
                (l.municipalityFee, l.explainMunicipality),
                (l.utilityDepositLabel(utilName), l.explainUtilityDeposit),
                (l.chillerCooling, l.explainCooling),
                (l.numberOfCheques, l.explainCheques),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t, style: context.text.titleSmall),
                      const SizedBox(height: 2),
                      Text(b, style: context.text.bodySmall?.copyWith(height: 1.45)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        DisclaimerCard(extra: l.feesEstimateNote(ReferenceData.lastReviewed)),
      ],
    );
  }
}
