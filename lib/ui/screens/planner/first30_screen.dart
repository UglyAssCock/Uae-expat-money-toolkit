import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/first30.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';
import 'budget_screens.dart';

class First30Screen extends StatefulWidget {
  const First30Screen({super.key});
  @override
  State<First30Screen> createState() => _First30ScreenState();
}

class _First30ScreenState extends State<First30Screen> with PersistedForm {
  final Set<First30Item> _paid = {};
  First30Result? _r;
  ValidationException? _e;
  bool _used = false;

  /// Editable starting estimates for a single person moving to Dubai.
  static const Map<First30Item, double> _defaults = {
    First30Item.temporaryAccommodation: 3000,
    First30Item.initialRent: 20000,
    First30Item.securityDeposit: 4000,
    First30Item.agencyCommission: 4200,
    First30Item.transportation: 600,
    First30Item.food: 1500,
    First30Item.simCard: 150,
    First30Item.internet: 400,
    First30Item.utilityDeposits: 2000,
    First30Item.householdEssentials: 3000,
    First30Item.visaExpenses: 0,
    First30Item.emergencyMoney: 5000,
  };

  @override
  String get memoryKey => 'first30';

  @override
  Map<String, Object?> extraState() => {
        '_paid': [for (final p in _paid) p.name],
        '_init': true,
      };

  @override
  void restoreExtra(Map<String, Object?> json) {
    if (json['_init'] != true) {
      for (final e in _defaults.entries) {
        f.set(e.key.name, e.value);
      }
      f.set('contingency', First30Calculator.defaultContingencyPct);
    }
    final paid = json['_paid'];
    if (paid is List) {
      for (final p in paid) {
        final i = First30Item.values.where((e) => e.name == p).firstOrNull;
        if (i != null) _paid.add(i);
      }
    }
  }

  @override
  void recalc() => setState(() {
        _r = null;
        _e = null;
        try {
          _r = const First30Calculator().calculate(
            {
              for (final i in First30Item.values)
                i: First30Entry(amount: f.value(i.name), paid: _paid.contains(i)),
            },
            contingencyPct: f.value('contingency') ?? 0,
          );
          _used = true;
        } on ValidationException catch (e) {
          _e = e;
        }
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final fc = FinanceColors.of(context);
    final r = _r;
    return ToolScaffold(
      title: l.toolFirst30,
      used: _used,
      onReset: () async {
        await clearMemory();
        _paid.clear();
        restoreExtra(const {});
        recalc();
        persist();
      },
      children: [
        NoteCard(text: l.first30Intro),
        if (r != null) ...[
          HeroResult(
            label: l.recommendedArrivalBudget,
            value: r.recommendedArrivalBudget,
            caption: l.arrivalBudgetCaption,
            chips: ['${l.paidItems}: ${r.paidCount}/${r.itemCount}'],
          ),
          StatGrid(tiles: [
            StatTile(label: l.firstMonthCost, value: fm.aed(r.firstMonthCost), icon: Icons.calendar_today_outlined),
            StatTile(label: l.minimumStartingFunds, value: fm.aed(r.minimumStartingFunds), icon: Icons.account_balance_outlined),
            StatTile(label: l.emergencyReserve, value: fm.aed(r.emergencyReserve), icon: Icons.health_and_safety_outlined),
            StatTile(label: l.contingencyBuffer, value: fm.aed(r.contingency), icon: Icons.shield_outlined),
          ]),
          SectionCard(
            child: ProgressBarRow(
              label: l.paidSoFar(fm.aed(r.paidTotal, decimals: 0)),
              value: '${l.remaining}: ${fm.aed(r.remainingToPay, decimals: 0)}',
              progress: r.minimumStartingFunds == 0 ? 0 : r.paidTotal / r.minimumStartingFunds,
              color: fc.positive,
            ),
          ),
        ],
        if (_e != null) ErrorBanner(message: issueText(l, _e!.issue)),
        SectionCard(
          title: l.checklist,
          subtitle: l.checklistHint,
          child: Column(children: [
            for (final i in First30Item.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Checkbox(
                      value: _paid.contains(i),
                      onChanged: (v) {
                        setState(() => v == true ? _paid.add(i) : _paid.remove(i));
                        recalc();
                        persist();
                      },
                    ),
                    Expanded(
                      child: AmountField(
                        controller: f[i.name],
                        label: l.first30Label(i),
                        estimate: true,
                        errorText: _e?.field == i.name ? issueText(l, _e!.issue) : null,
                      ),
                    ),
                  ],
                ),
              ),
            AmountField(
              controller: f['contingency'],
              label: l.contingencyPct,
              helper: l.contingencyHelper,
              isPercent: true,
            ),
          ]),
        ),
        if (r != null)
          ResultActions(
            report: ResultReport(
              tool: ToolKind.first30,
              title: l.toolFirst30,
              headline: '${l.recommendedArrivalBudget}: ${fm.aed(r.recommendedArrivalBudget)}',
              summary: [
                '${l.firstMonthCost}: ${fm.aed(r.firstMonthCost)}',
                '${l.emergencyReserve}: ${fm.aed(r.emergencyReserve)}',
                '${l.minimumStartingFunds}: ${fm.aed(r.minimumStartingFunds)}',
                '${l.contingencyBuffer}: ${fm.aed(r.contingency)}',
              ],
              details: [
                for (final i in First30Item.values)
                  '${_paid.contains(i) ? '[x]' : '[ ]'} ${l.first30Label(i)}: ${fm.aed(f.value(i.name) ?? 0)}',
              ],
            ),
          ),
        const DisclaimerCard(),
      ],
    );
  }
}
