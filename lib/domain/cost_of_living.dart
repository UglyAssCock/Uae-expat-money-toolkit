import '../data/reference_data.dart';
import 'common.dart';

enum CostGroup { housing, food, transport, family, personal }

enum CostItem {
  rent(CostGroup.housing),
  electricity(CostGroup.housing),
  water(CostGroup.housing),
  cooling(CostGroup.housing),
  internet(CostGroup.housing),
  groceries(CostGroup.food),
  restaurants(CostGroup.food),
  coffee(CostGroup.food),
  publicTransport(CostGroup.transport),
  fuel(CostGroup.transport),
  carMaintenance(CostGroup.transport),
  parking(CostGroup.transport),
  salik(CostGroup.transport),
  taxi(CostGroup.transport),
  schoolFees(CostGroup.family),
  childcare(CostGroup.family),
  childActivities(CostGroup.family),
  mobile(CostGroup.personal),
  clothing(CostGroup.personal),
  entertainment(CostGroup.personal),
  gym(CostGroup.personal),
  healthcare(CostGroup.personal),
  insurance(CostGroup.personal),
  other(CostGroup.personal);

  const CostItem(this.group);
  final CostGroup group;
}

enum LivingStandard { budget, comfortable, premium }

enum HouseholdType { single, couple, coupleOneChild, coupleTwoChildren, custom }

enum Accommodation {
  sharedRoom,
  studio,
  oneBed,
  twoBed,
  threeBed,
  villa,
  withFamily,
}

class Household {
  const Household(this.adults, this.children);
  final int adults;
  final int children;

  int get people => adults + children;

  static Household of(HouseholdType t, {int adults = 1, int children = 0}) =>
      switch (t) {
        HouseholdType.single => const Household(1, 0),
        HouseholdType.couple => const Household(2, 0),
        HouseholdType.coupleOneChild => const Household(2, 1),
        HouseholdType.coupleTwoChildren => const Household(2, 2),
        HouseholdType.custom =>
          Household(adults.clamp(1, 10), children.clamp(0, 10)),
      };
}

/// Builds editable default estimates. These are illustrative assumptions for
/// planning, not survey data; every value can be overridden by the user.
class CostOfLivingPresets {
  CostOfLivingPresets._();

  /// Monthly AED for one adult in Dubai: [budget, comfortable, premium].
  static const Map<CostItem, List<double>> _base = {
    CostItem.electricity: [150, 300, 600],
    CostItem.water: [60, 120, 200],
    CostItem.cooling: [0, 200, 400],
    CostItem.internet: [200, 360, 450],
    CostItem.groceries: [800, 1400, 2500],
    CostItem.restaurants: [300, 900, 2500],
    CostItem.coffee: [100, 300, 600],
    CostItem.publicTransport: [350, 100, 0],
    CostItem.fuel: [0, 500, 900],
    CostItem.carMaintenance: [0, 300, 600],
    CostItem.parking: [0, 150, 400],
    CostItem.salik: [0, 150, 300],
    CostItem.taxi: [150, 250, 600],
    CostItem.mobile: [100, 200, 400],
    CostItem.clothing: [150, 400, 1000],
    CostItem.entertainment: [200, 600, 1500],
    CostItem.gym: [0, 250, 600],
    CostItem.healthcare: [100, 200, 400],
    CostItem.insurance: [0, 200, 600],
    CostItem.other: [200, 500, 1000],
  };

  /// Per child, monthly.
  static const Map<CostItem, List<double>> _perChild = {
    CostItem.schoolFees: [1500, 3500, 7000],
    CostItem.childcare: [500, 1500, 3000],
    CostItem.childActivities: [150, 400, 1000],
  };

  static const List<double> _rentFactor = [0.85, 1.0, 1.4];

  static PropertyType? propertyFor(Accommodation a) => switch (a) {
        Accommodation.sharedRoom => PropertyType.shared,
        Accommodation.studio => PropertyType.studio,
        Accommodation.oneBed => PropertyType.oneBed,
        Accommodation.twoBed => PropertyType.twoBed,
        Accommodation.threeBed => PropertyType.threeBed,
        Accommodation.villa => PropertyType.villa,
        Accommodation.withFamily => null,
      };

  static double monthlyRent(
      Emirate e, Accommodation a, LivingStandard s) {
    final p = propertyFor(a);
    if (p == null) return 0;
    return round2(RentEstimates.of(e, p) / 12 * _rentFactor[s.index]);
  }

  static Map<CostItem, double> defaults({
    required Emirate emirate,
    required Household household,
    required Accommodation accommodation,
    required LivingStandard standard,
  }) {
    final s = standard.index;
    final level = EmiratePriceLevel.of(emirate);
    final a = household.adults;
    final c = household.children;
    final shared = accommodation == Accommodation.sharedRoom;
    final withFamily = accommodation == Accommodation.withFamily;

    double scaleFor(CostItem item) {
      switch (item) {
        case CostItem.groceries:
        case CostItem.restaurants:
        case CostItem.coffee:
          return a + 0.6 * c;
        case CostItem.mobile:
        case CostItem.clothing:
        case CostItem.healthcare:
        case CostItem.gym:
        case CostItem.insurance:
          return a + 0.5 * c;
        case CostItem.entertainment:
        case CostItem.other:
          return 1 + 0.5 * (a - 1) + 0.3 * c;
        case CostItem.electricity:
        case CostItem.water:
        case CostItem.cooling:
          final base = 1 + 0.25 * (household.people - 1);
          return shared ? 0.35 : (withFamily ? 0.3 : base);
        case CostItem.internet:
          return shared ? 0.35 : (withFamily ? 0 : 1);
        case CostItem.publicTransport:
        case CostItem.taxi:
          return a + 0.3 * c;
        case CostItem.fuel:
        case CostItem.carMaintenance:
        case CostItem.parking:
        case CostItem.salik:
          return 1 + 0.4 * (a - 1);
        default:
          return 1;
      }
    }

    final out = <CostItem, double>{};
    for (final item in CostItem.values) {
      if (item == CostItem.rent) {
        out[item] = monthlyRent(emirate, accommodation, standard);
        continue;
      }
      final perChild = _perChild[item];
      if (perChild != null) {
        out[item] = round2(perChild[s] * c * level);
        continue;
      }
      var v = _base[item]![s] * scaleFor(item) * level;
      if (item == CostItem.salik && !EmiratePriceLevel.hasRoadTolls(emirate)) {
        v = 0;
      }
      out[item] = (v / 5).roundToDouble() * 5; // tidy round numbers
    }
    return out;
  }
}

class CostOfLivingResult {
  const CostOfLivingResult({
    required this.monthlyTotal,
    required this.byGroup,
    required this.income,
    required this.remaining,
    required this.savingsPct,
  });

  final double monthlyTotal;
  final Map<CostGroup, double> byGroup;
  final double income;

  /// Income minus expenses (negative = monthly shortfall).
  final double remaining;
  final double savingsPct;

  double get annualTotal => monthlyTotal * 12;
  double get monthlySavings => remaining > 0 ? remaining : 0;
  double get annualSavings => monthlySavings * 12;
  bool get hasShortfall => remaining < 0;
}

class CostOfLivingCalculator {
  const CostOfLivingCalculator();

  CostOfLivingResult calculate(Map<CostItem, double?> values, double? income) {
    final inc = requireNonNegative('income', income);
    final byGroup = {for (final g in CostGroup.values) g: 0.0};
    var total = 0.0;
    for (final item in CostItem.values) {
      final v = requireNonNegative(item.name, values[item]);
      byGroup[item.group] = byGroup[item.group]! + v;
      total += v;
    }
    final remaining = inc - total;
    return CostOfLivingResult(
      monthlyTotal: round2(total),
      byGroup: byGroup.map((k, v) => MapEntry(k, round2(v))),
      income: inc,
      remaining: round2(remaining),
      savingsPct: inc > 0 ? remaining / inc * 100 : 0,
    );
  }
}
