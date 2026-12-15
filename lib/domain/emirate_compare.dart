import 'common.dart';
import 'cost_of_living.dart';

enum CompareCategory {
  rent,
  utilities,
  transportation,
  groceries,
  entertainment,
  school,
}

class EmirateComparisonRow {
  const EmirateComparisonRow(this.emirate, this.values, this.total);
  final Emirate emirate;
  final Map<CompareCategory, double> values;
  final double total;
}

class EmirateComparisonResult {
  const EmirateComparisonResult(this.rows, this.lowestIndex, this.highestIndex);
  final List<EmirateComparisonRow> rows;
  final int lowestIndex;
  final int highestIndex;

  double get spread => rows.isEmpty
      ? 0
      : rows[highestIndex].total - rows[lowestIndex].total;
}

class EmirateComparator {
  const EmirateComparator();

  /// Editable starting values for one emirate (monthly AED), derived from the
  /// cost-of-living presets for the given household and accommodation.
  static Map<CompareCategory, double> defaultsFor(
    Emirate e, {
    Household household = const Household(1, 0),
    Accommodation accommodation = Accommodation.oneBed,
    LivingStandard standard = LivingStandard.comfortable,
  }) {
    final d = CostOfLivingPresets.defaults(
      emirate: e,
      household: household,
      accommodation: accommodation,
      standard: standard,
    );
    double sum(Iterable<CostItem> items) =>
        items.fold(0.0, (a, i) => a + (d[i] ?? 0));
    return {
      CompareCategory.rent: d[CostItem.rent]!,
      CompareCategory.utilities: sum([
        CostItem.electricity,
        CostItem.water,
        CostItem.cooling,
        CostItem.internet,
      ]),
      CompareCategory.transportation: sum([
        CostItem.publicTransport,
        CostItem.fuel,
        CostItem.carMaintenance,
        CostItem.parking,
        CostItem.salik,
        CostItem.taxi,
      ]),
      CompareCategory.groceries: d[CostItem.groceries]!,
      CompareCategory.entertainment:
          sum([CostItem.entertainment, CostItem.restaurants]),
      CompareCategory.school: d[CostItem.schoolFees]!,
    };
  }

  EmirateComparisonResult compare(
      Map<Emirate, Map<CompareCategory, double?>> input) {
    if (input.length < 2) {
      throw ValidationException('emirates', InputIssue.required);
    }
    final rows = <EmirateComparisonRow>[];
    for (final entry in input.entries) {
      final clean = <CompareCategory, double>{};
      var total = 0.0;
      for (final c in CompareCategory.values) {
        final v = requireNonNegative(
            '${entry.key.name}.${c.name}', entry.value[c]);
        clean[c] = v;
        total += v;
      }
      rows.add(EmirateComparisonRow(entry.key, clean, round2(total)));
    }
    var lo = 0, hi = 0;
    for (var k = 1; k < rows.length; k++) {
      if (rows[k].total < rows[lo].total) lo = k;
      if (rows[k].total > rows[hi].total) hi = k;
    }
    return EmirateComparisonResult(rows, lo, hi);
  }
}
