import 'dart:math' as math;

import 'common.dart';

// ---------------------------------------------------------------------------
// Monthly budget
// ---------------------------------------------------------------------------

enum BudgetCategory {
  housing,
  food,
  transport,
  utilities,
  family,
  personal,
  other,
}

class BudgetResult {
  const BudgetResult({
    required this.income,
    required this.totalExpenses,
    required this.remaining,
    required this.savingsPct,
    required this.shares,
  });

  final double income;
  final double totalExpenses;

  /// Income minus expenses; this is what can be saved (negative = deficit).
  final double remaining;
  final double savingsPct;

  /// Share of income per category, in %.
  final Map<BudgetCategory, double> shares;

  double get savings => math.max(0, remaining);
  bool get isDeficit => remaining < 0;
}

class BudgetCalculator {
  const BudgetCalculator();

  BudgetResult calculate(double? income, Map<BudgetCategory, double?> expenses) {
    final inc = requirePositive('income', income);
    var total = 0.0;
    final clean = <BudgetCategory, double>{};
    for (final c in BudgetCategory.values) {
      final v = requireNonNegative(c.name, expenses[c]);
      clean[c] = v;
      total += v;
    }
    final remaining = inc - total;
    return BudgetResult(
      income: inc,
      totalExpenses: round2(total),
      remaining: round2(remaining),
      savingsPct: remaining / inc * 100,
      shares: clean.map((k, v) => MapEntry(k, v / inc * 100)),
    );
  }
}

// ---------------------------------------------------------------------------
// Emergency fund
// ---------------------------------------------------------------------------

class EmergencyFundResult {
  const EmergencyFundResult({
    required this.target,
    required this.current,
    required this.gap,
    required this.progressPct,
    required this.monthsToTarget,
  });

  final double target;
  final double current;
  final double gap;
  final double progressPct;

  /// Months needed at the given monthly saving, or null if not computable.
  final int? monthsToTarget;
}

class EmergencyFundCalculator {
  const EmergencyFundCalculator();

  EmergencyFundResult calculate({
    required double? monthlyExpenses,
    required int months,
    double? currentSavings,
    double? monthlySaving,
  }) {
    final exp = requirePositive('monthlyExpenses', monthlyExpenses);
    if (months <= 0 || months > 24) {
      throw ValidationException('months', InputIssue.percentOutOfRange);
    }
    final current = requireNonNegative('currentSavings', currentSavings);
    final saving = requireNonNegative('monthlySaving', monthlySaving);
    final target = exp * months;
    final gap = math.max(0.0, target - current);
    return EmergencyFundResult(
      target: round2(target),
      current: current,
      gap: round2(gap),
      progressPct: math.min(100, current / target * 100),
      monthsToTarget: gap == 0 ? 0 : (saving > 0 ? (gap / saving).ceil() : null),
    );
  }
}

// ---------------------------------------------------------------------------
// Savings goal
// ---------------------------------------------------------------------------

class SavingsGoalResult {
  const SavingsGoalResult({
    required this.target,
    required this.current,
    required this.remaining,
    required this.progressPct,
    required this.monthsNeeded,
    required this.completionDate,
    required this.requiredMonthly,
    required this.monthsToDeadline,
  });

  final double target;
  final double current;
  final double remaining;
  final double progressPct;

  /// Months to reach the goal at the entered contribution (null if the
  /// contribution is zero and the goal is not yet reached).
  final int? monthsNeeded;
  final DateTime? completionDate;

  /// Monthly saving needed to hit the target date (null without a date).
  final double? requiredMonthly;
  final int? monthsToDeadline;
}

class SavingsGoalCalculator {
  const SavingsGoalCalculator();

  /// Adds [months] calendar months, clamping the day to the month length.
  static DateTime addMonths(DateTime d, int months) {
    final y = d.year + ((d.month - 1 + months) ~/ 12);
    final m = (d.month - 1 + months) % 12 + 1;
    final lastDay = DateTime.utc(y, m + 1, 0).day;
    return DateTime.utc(y, m, math.min(d.day, lastDay));
  }

  /// Whole months from [from] until [to] (rounded up, minimum 1 when [to] is
  /// in the future).
  static int monthsUntil(DateTime from, DateTime to) {
    final f = dateOnly(from);
    final t = dateOnly(to);
    if (!t.isAfter(f)) return 0;
    var months = (t.year - f.year) * 12 + (t.month - f.month);
    if (t.day > f.day) months += 1;
    return math.max(1, months);
  }

  SavingsGoalResult calculate({
    required double? target,
    double? current,
    double? monthlyContribution,
    DateTime? targetDate,
    required DateTime today,
  }) {
    final t = requirePositive('target', target);
    final cur = requireNonNegative('current', current);
    final contrib = requireNonNegative('monthlyContribution', monthlyContribution);
    final remaining = math.max(0.0, t - cur);

    int? monthsNeeded;
    DateTime? completion;
    if (remaining == 0) {
      monthsNeeded = 0;
      completion = dateOnly(today);
    } else if (contrib > 0) {
      monthsNeeded = (remaining / contrib).ceil();
      completion = addMonths(dateOnly(today), monthsNeeded);
    }

    double? required;
    int? monthsToDeadline;
    if (targetDate != null) {
      monthsToDeadline = monthsUntil(today, targetDate);
      if (monthsToDeadline == 0) {
        if (remaining > 0) {
          throw ValidationException('targetDate', InputIssue.endBeforeStart);
        }
        required = 0;
      } else {
        required = round2(remaining / monthsToDeadline);
      }
    }

    return SavingsGoalResult(
      target: t,
      current: cur,
      remaining: round2(remaining),
      progressPct: math.min(100, cur / t * 100),
      monthsNeeded: monthsNeeded,
      completionDate: completion,
      requiredMonthly: required,
      monthsToDeadline: monthsToDeadline,
    );
  }
}

// ---------------------------------------------------------------------------
// Money transfer (remittance)
// ---------------------------------------------------------------------------

class RemittanceResult {
  const RemittanceResult({
    required this.amountAed,
    required this.fee,
    required this.totalAed,
    required this.received,
    required this.effectiveRate,
    required this.costPct,
  });

  final double amountAed;
  final double fee;

  /// Total AED you pay (amount + fee).
  final double totalAed;

  /// Estimated amount received in the destination currency.
  final double received;

  /// Destination units received per AED actually paid.
  final double effectiveRate;

  /// Fee as a % of the total paid.
  final double costPct;
}

class RemittanceCalculator {
  const RemittanceCalculator();

  /// [rate] is destination-currency units per 1 AED, as quoted by the
  /// provider (enter it manually; it must be verified before sending).
  RemittanceResult calculate({
    required double? amountAed,
    required double? rate,
    double? fixedFee,
    double? feePct,
  }) {
    final amount = requirePositive('amountAed', amountAed);
    final r = requirePositive('rate', rate);
    final fixed = requireNonNegative('fixedFee', fixedFee);
    final pct = requirePercent('feePct', feePct, max: 50);
    final fee = fixed + amount * pct / 100;
    final total = amount + fee;
    final received = amount * r;
    return RemittanceResult(
      amountAed: amount,
      fee: round2(fee),
      totalAed: round2(total),
      received: round2(received),
      effectiveRate: received / total,
      costPct: fee / total * 100,
    );
  }
}
