import 'common.dart';

/// Items on the "First 30 days in the UAE" checklist.
enum First30Item {
  temporaryAccommodation,
  initialRent,
  securityDeposit,
  agencyCommission,
  transportation,
  food,
  simCard,
  internet,
  utilityDeposits,
  householdEssentials,
  visaExpenses,
  emergencyMoney,
}

class First30Entry {
  const First30Entry({required this.amount, this.paid = false});
  final double? amount;
  final bool paid;
}

class First30Result {
  const First30Result({
    required this.firstMonthCost,
    required this.emergencyReserve,
    required this.minimumStartingFunds,
    required this.contingency,
    required this.recommendedArrivalBudget,
    required this.paidTotal,
    required this.remainingToPay,
    required this.paidCount,
    required this.itemCount,
  });

  /// All planned costs excluding the emergency reserve.
  final double firstMonthCost;
  final double emergencyReserve;

  /// First-month costs plus the emergency reserve.
  final double minimumStartingFunds;

  /// Safety buffer for unplanned costs.
  final double contingency;

  /// Minimum starting funds plus the contingency buffer.
  final double recommendedArrivalBudget;
  final double paidTotal;
  final double remainingToPay;
  final int paidCount;
  final int itemCount;
}

class First30Calculator {
  const First30Calculator();

  /// Default contingency buffer applied on top of planned costs.
  static const double defaultContingencyPct = 10;

  First30Result calculate(
    Map<First30Item, First30Entry> entries, {
    double contingencyPct = defaultContingencyPct,
  }) {
    final pct = requirePercent('contingencyPct', contingencyPct);
    var costs = 0.0;
    var reserve = 0.0;
    var paid = 0.0;
    var paidCount = 0;
    var count = 0;
    for (final item in First30Item.values) {
      final e = entries[item];
      final v = requireNonNegative(item.name, e?.amount);
      if (item == First30Item.emergencyMoney) {
        reserve = v;
      } else {
        costs += v;
      }
      if (v > 0) count++;
      if (e != null && e.paid) {
        paid += v;
        if (v > 0) paidCount++;
      }
    }
    final minimum = costs + reserve;
    final contingency = costs * pct / 100;
    return First30Result(
      firstMonthCost: round2(costs),
      emergencyReserve: round2(reserve),
      minimumStartingFunds: round2(minimum),
      contingency: round2(contingency),
      recommendedArrivalBudget: round2(minimum + contingency),
      paidTotal: round2(paid),
      remainingToPay: round2(minimum - paid),
      paidCount: paidCount,
      itemCount: count,
    );
  }
}
