import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/repositories.dart';
import '../../../domain/common.dart';
import '../../../domain/planner.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

/// Shared persistence for planner forms: values survive restarts and are
/// removed by "Reset financial planner".
mixin PersistedForm<T extends StatefulWidget> on State<T> {
  late final NumberFields f = NumberFields(_changed);
  late final FormMemory _memory;
  bool _restoring = false;

  String get memoryKey;
  void recalc();

  Map<String, Object?> extraState() => const {};
  void restoreExtra(Map<String, Object?> json) {}

  @override
  void initState() {
    super.initState();
    _memory = context.services.memory(memoryKey);
    _restoring = true;
    final saved = _memory.read();
    f.restore(saved);
    restoreExtra(saved);
    _restoring = false;
    recalc();
  }

  void _changed() {
    if (_restoring) return;
    recalc();
    persist();
  }

  void persist() => _memory.write({...f.toJson(), ...extraState()});

  Future<void> clearMemory() async {
    _restoring = true;
    f.clear();
    _restoring = false;
    await _memory.clear();
  }

  @override
  void dispose() {
    f.dispose();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});
  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> with PersistedForm {
  BudgetResult? _r;
  ValidationException? _e;
  bool _used = false;

  @override
  String get memoryKey => 'budget';

  @override
  void recalc() => setState(() {
        _r = null;
        _e = null;
        if (f.value('income') == null) return;
        try {
          _r = const BudgetCalculator().calculate(
            f.value('income'),
            {for (final c in BudgetCategory.values) c: f.value(c.name)},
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
    String? err(String k) => _e?.field == k ? issueText(l, _e!.issue) : null;
    return ToolScaffold(
      title: l.toolBudget,
      used: _used,
      onReset: () async {
        await clearMemory();
        recalc();
      },
      children: [
        SectionCard(
          title: l.monthlyIncomeSection,
          child: AmountField(
            controller: f['income'],
            label: l.monthlySalary,
            helper: l.monthlyNetIncomeHelper,
            errorText: err('income'),
          ),
        ),
        SectionCard(
          title: l.monthlyExpenses,
          child: FieldColumn(children: [
            for (final c in BudgetCategory.values)
              AmountField(
                controller: f[c.name],
                label: l.budgetCategoryLabel(c),
                errorText: err(c.name),
              ),
          ]),
        ),
        if (r == null && _e == null) EmptyResult(text: l.budgetEmpty),
        if (r != null) ...[
          HeroResult(
            label: r.isDeficit ? l.monthlyDeficit : l.monthlySavings,
            value: r.remaining,
            negative: r.isDeficit,
            caption: '${l.savingsRate}: ${fm.percent(r.savingsPct)}',
            chips: ['${l.totalExpenses}: ${fm.aed(r.totalExpenses, decimals: 0)}'],
          ),
          SectionCard(
            title: l.whereMoneyGoes,
            child: Column(children: [
              for (final c in BudgetCategory.values)
                if ((r.shares[c] ?? 0) > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ProgressBarRow(
                      label: l.budgetCategoryLabel(c),
                      value: fm.percent(r.shares[c]!),
                      progress: r.shares[c]! / 100,
                    ),
                  ),
              ProgressBarRow(
                label: l.savings,
                value: fm.percent(r.savingsPct < 0 ? 0 : r.savingsPct),
                progress: r.savingsPct / 100,
                color: fc.positive,
              ),
            ]),
          ),
          NoteCard(
            tone: r.savingsPct >= 20 ? NoteTone.success : NoteTone.info,
            text: r.isDeficit
                ? l.budgetTipDeficit
                : (r.savingsPct >= 20 ? l.budgetTipGood : l.budgetTipLow),
          ),
          ResultActions(
            report: ResultReport(
              tool: ToolKind.budget,
              title: l.toolBudget,
              headline: '${r.isDeficit ? l.monthlyDeficit : l.monthlySavings}: ${fm.aed(r.remaining)}',
              summary: [
                '${l.monthlySalary}: ${fm.aed(r.income)}',
                '${l.totalExpenses}: ${fm.aed(r.totalExpenses)}',
                '${l.savingsRate}: ${fm.percent(r.savingsPct)}',
              ],
              details: [
                for (final c in BudgetCategory.values)
                  '${l.budgetCategoryLabel(c)}: ${fm.aed(f.value(c.name) ?? 0)} (${fm.percent(r.shares[c]!)})',
              ],
            ),
          ),
        ],
        const DisclaimerCard(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class EmergencyFundScreen extends StatefulWidget {
  const EmergencyFundScreen({super.key});
  @override
  State<EmergencyFundScreen> createState() => _EmergencyFundScreenState();
}

class _EmergencyFundScreenState extends State<EmergencyFundScreen> with PersistedForm {
  int _months = 6;
  EmergencyFundResult? _r;
  ValidationException? _e;
  bool _used = false;

  @override
  String get memoryKey => 'emergency';

  @override
  Map<String, Object?> extraState() => {'_months': _months};

  @override
  void restoreExtra(Map<String, Object?> json) {
    final m = json['_months'];
    if (m is int && (m == 3 || m == 6 || m == 12)) _months = m;
  }

  @override
  void recalc() => setState(() {
        _r = null;
        _e = null;
        if (f.value('expenses') == null) return;
        try {
          _r = const EmergencyFundCalculator().calculate(
            monthlyExpenses: f.value('expenses'),
            months: _months,
            currentSavings: f.value('current'),
            monthlySaving: f.value('saving'),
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
    String? err(String k) => _e?.field == k ? issueText(l, _e!.issue) : null;
    return ToolScaffold(
      title: l.toolEmergency,
      used: _used,
      onReset: () async {
        await clearMemory();
        setState(() => _months = 6);
        recalc();
      },
      children: [
        SectionCard(
          child: FieldColumn(children: [
            AmountField(
              controller: f['expenses'],
              label: l.essentialMonthlyExpenses,
              helper: l.essentialExpensesHelper,
              errorText: err('monthlyExpenses'),
            ),
            Text(l.coverage, style: context.text.labelLarge),
            SegmentedButton<int>(
              segments: [
                for (final m in const [3, 6, 12])
                  ButtonSegment(value: m, label: Text(l.monthsCount(m))),
              ],
              selected: {_months},
              showSelectedIcon: false,
              onSelectionChanged: (s) {
                _months = s.first;
                recalc();
                persist();
              },
            ),
            AmountField(controller: f['current'], label: l.currentSavings, errorText: err('currentSavings')),
            AmountField(controller: f['saving'], label: l.monthlySavingAmount, errorText: err('monthlySaving')),
          ]),
        ),
        if (r == null && _e == null) EmptyResult(text: l.emergencyEmpty),
        if (r != null) ...[
          HeroResult(
            label: l.recommendedFund,
            value: r.target,
            caption: l.monthsOfExpenses(_months),
          ),
          SectionCard(
            child: Column(children: [
              ProgressBarRow(
                label: l.progress,
                value: fm.percent(r.progressPct),
                progress: r.progressPct / 100,
                color: fc.positive,
              ),
              const SizedBox(height: 14),
              StatGrid(tiles: [
                StatTile(label: l.currentSavings, value: fm.aed(r.current), icon: Icons.savings_outlined),
                StatTile(label: l.stillNeeded, value: fm.aed(r.gap), icon: Icons.flag_outlined,
                    color: r.gap > 0 ? fc.warning : fc.positive),
              ]),
              const SizedBox(height: 10),
              Text(
                r.monthsToTarget == null
                    ? l.enterMonthlySaving
                    : (r.monthsToTarget == 0 ? l.goalReached : l.monthsToGoal(r.monthsToTarget!)),
                style: context.text.bodyMedium,
              ),
            ]),
          ),
          NoteCard(text: l.emergencyTip),
          ResultActions(
            report: ResultReport(
              tool: ToolKind.emergencyFund,
              title: l.toolEmergency,
              headline: '${l.recommendedFund}: ${fm.aed(r.target)}',
              summary: [
                l.monthsOfExpenses(_months),
                '${l.currentSavings}: ${fm.aed(r.current)}',
                '${l.stillNeeded}: ${fm.aed(r.gap)}',
                if (r.monthsToTarget != null && r.monthsToTarget! > 0) l.monthsToGoal(r.monthsToTarget!),
              ],
            ),
          ),
        ],
        const DisclaimerCard(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class SavingsGoalScreen extends StatefulWidget {
  const SavingsGoalScreen({super.key});
  @override
  State<SavingsGoalScreen> createState() => _SavingsGoalScreenState();
}

class _SavingsGoalScreenState extends State<SavingsGoalScreen> with PersistedForm {
  DateTime? _deadline;
  SavingsGoalResult? _r;
  ValidationException? _e;
  bool _used = false;

  @override
  String get memoryKey => 'savingsGoal';

  @override
  Map<String, Object?> extraState() => {'_deadline': _deadline?.toIso8601String()};

  @override
  void restoreExtra(Map<String, Object?> json) {
    final d = json['_deadline'];
    if (d is String) _deadline = DateTime.tryParse(d);
  }

  @override
  void recalc() => setState(() {
        _r = null;
        _e = null;
        if (f.value('target') == null) return;
        try {
          _r = const SavingsGoalCalculator().calculate(
            target: f.value('target'),
            current: f.value('current'),
            monthlyContribution: f.value('monthly'),
            targetDate: _deadline,
            today: DateTime.now(),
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
    String? err(String k) => _e?.field == k ? issueText(l, _e!.issue) : null;
    return ToolScaffold(
      title: l.toolSavings,
      used: _used,
      onReset: () async {
        await clearMemory();
        setState(() => _deadline = null);
        recalc();
      },
      children: [
        SectionCard(
          child: FieldColumn(children: [
            AmountField(controller: f['target'], label: l.savingsTarget, errorText: err('target')),
            AmountField(controller: f['current'], label: l.currentSavings, errorText: err('current')),
            AmountField(controller: f['monthly'], label: l.monthlyContribution, errorText: err('monthlyContribution')),
            DateField(
              label: l.targetDateOptional,
              value: _deadline,
              firstDate: DateTime.now(),
              errorText: err('targetDate'),
              onChanged: (d) {
                _deadline = d;
                recalc();
                persist();
              },
            ),
            if (_deadline != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () {
                    _deadline = null;
                    recalc();
                    persist();
                  },
                  icon: const Icon(Icons.close_rounded),
                  label: Text(l.clearDate),
                ),
              ),
          ]),
        ),
        if (r == null && _e == null) EmptyResult(text: l.savingsEmpty),
        if (_e != null && err(_e!.field) == null) ErrorBanner(message: issueText(l, _e!.issue)),
        if (r != null) ...[
          HeroResult(
            label: l.remainingAmount,
            value: r.remaining,
            caption: r.completionDate == null
                ? l.enterMonthlySaving
                : l.estimatedCompletion(fm.date(r.completionDate!)),
            chips: [
              if (r.monthsNeeded != null) l.monthsCount(r.monthsNeeded!),
              '${l.progress}: ${fm.percent(r.progressPct)}',
            ],
          ),
          SectionCard(
            child: Column(children: [
              ProgressBarRow(
                label: l.progress,
                value: '${fm.aed(r.current, decimals: 0)} / ${fm.aed(r.target, decimals: 0)}',
                progress: r.progressPct / 100,
                color: fc.positive,
              ),
              if (r.requiredMonthly != null) ...[
                const SizedBox(height: 14),
                StatGrid(tiles: [
                  StatTile(
                    label: l.requiredMonthlySaving,
                    value: fm.aed(r.requiredMonthly!),
                    icon: Icons.event_available_outlined,
                    color: (f.value('monthly') ?? 0) >= r.requiredMonthly! ? fc.positive : fc.warning,
                  ),
                  StatTile(
                    label: l.monthsToDeadline,
                    value: '${r.monthsToDeadline}',
                    icon: Icons.hourglass_bottom_rounded,
                  ),
                ]),
              ],
            ]),
          ),
          ResultActions(
            report: ResultReport(
              tool: ToolKind.savingsGoal,
              title: l.toolSavings,
              headline: '${l.remainingAmount}: ${fm.aed(r.remaining)}',
              summary: [
                '${l.savingsTarget}: ${fm.aed(r.target)}',
                '${l.currentSavings}: ${fm.aed(r.current)}',
                if (r.completionDate != null) l.estimatedCompletion(fm.date(r.completionDate!)),
                if (r.requiredMonthly != null) '${l.requiredMonthlySaving}: ${fm.aed(r.requiredMonthly!)}',
              ],
            ),
          ),
        ],
        NoteCard(text: l.savingsNoInterest),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class RemittanceScreen extends StatefulWidget {
  const RemittanceScreen({super.key});
  @override
  State<RemittanceScreen> createState() => _RemittanceScreenState();
}

class _RemittanceScreenState extends State<RemittanceScreen> with PersistedForm {
  late final TextEditingController _country = TextEditingController();
  late final TextEditingController _currency = TextEditingController();
  RemittanceResult? _r;
  ValidationException? _e;
  bool _used = false;

  @override
  String get memoryKey => 'remittance';

  @override
  Map<String, Object?> extraState() =>
      {'_country': _country.text, '_currency': _currency.text};

  @override
  void restoreExtra(Map<String, Object?> json) {
    _country.text = json['_country'] as String? ?? '';
    _currency.text = json['_currency'] as String? ?? '';
  }

  @override
  void dispose() {
    _country.dispose();
    _currency.dispose();
    super.dispose();
  }

  String get _code {
    final c = _currency.text.trim().toUpperCase();
    return c.isEmpty ? '' : c;
  }

  @override
  void recalc() => setState(() {
        _r = null;
        _e = null;
        if (f.value('amount') == null || f.value('rate') == null) return;
        try {
          _r = const RemittanceCalculator().calculate(
            amountAed: f.value('amount'),
            rate: f.value('rate'),
            fixedFee: f.value('fee'),
            feePct: f.value('feePct'),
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
    final r = _r;
    final code = _code.isEmpty ? l.destinationCurrencyShort : _code;
    String? err(String k) => _e?.field == k ? issueText(l, _e!.issue) : null;
    return ToolScaffold(
      title: l.toolRemittance,
      used: _used,
      onReset: () async {
        _country.clear();
        _currency.clear();
        await clearMemory();
        recalc();
      },
      children: [
        NoteCard(tone: NoteTone.warning, text: l.rateVerifyWarning),
        SectionCard(
          child: FieldColumn(children: [
            AmountField(controller: f['amount'], label: l.amountToSend, errorText: err('amountAed')),
            FieldRow(children: [
              TextField(
                controller: _country,
                decoration: InputDecoration(labelText: l.destinationCountry),
                onChanged: (_) => persist(),
              ),
              TextField(
                controller: _currency,
                maxLength: 3,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l.currencyCode, counterText: '', hintText: 'INR'),
                onChanged: (_) {
                  setState(() {});
                  persist();
                },
              ),
            ]),
            AmountField(
              controller: f['rate'],
              label: l.exchangeRateLabel(code),
              suffix: code,
              helper: l.exchangeRateHelper,
              errorText: err('rate'),
            ),
            FieldRow(children: [
              AmountField(controller: f['fee'], label: l.transferFee, errorText: err('fixedFee')),
              AmountField(controller: f['feePct'], label: l.percentFee, isPercent: true, errorText: err('feePct')),
            ]),
          ]),
        ),
        if (r == null && _e == null) EmptyResult(text: l.remittanceEmpty),
        if (r != null) ...[
          HeroResult(
            label: l.estimatedReceived,
            value: r.received,
            caption: _country.text.trim().isEmpty ? null : _country.text.trim(),
            chips: ['${l.totalAedRequired}: ${fm.aed(r.totalAed)}'],
          ),
          BreakdownCard(
            title: l.calculationBreakdown,
            rows: [
              KeyValueRow(l.amountToSend, fm.aed(r.amountAed)),
              KeyValueRow(l.totalTransferCost, fm.aed(r.fee)),
              KeyValueRow(l.totalAedRequired, fm.aed(r.totalAed), emphasis: true),
              KeyValueRow(l.estimatedReceived, fm.currency(r.received, code), emphasis: true),
              KeyValueRow(l.effectiveRate, '1 AED = ${fm.number(r.effectiveRate, decimals: 2)} $code'),
              KeyValueRow(l.costPercent, fm.percent(r.costPct)),
            ],
          ),
          ResultActions(
            report: ResultReport(
              tool: ToolKind.remittance,
              title: l.toolRemittance,
              headline: '${l.estimatedReceived}: ${fm.currency(r.received, code)}',
              summary: [
                if (_country.text.trim().isNotEmpty) '${l.destinationCountry}: ${_country.text.trim()}',
                '${l.totalAedRequired}: ${fm.aed(r.totalAed)}',
                '${l.totalTransferCost}: ${fm.aed(r.fee)}',
                '${l.rateUsed}: 1 AED = ${f['rate'].text} $code',
              ],
            ),
          ),
        ],
        const DisclaimerCard(),
      ],
    );
  }
}
