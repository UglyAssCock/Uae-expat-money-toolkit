import '../data/reference_data.dart';
import 'common.dart';

enum VisaCategory {
  employment,
  family,
  spouse,
  child,
  domesticWorker,
  residenceRenewal,
  emiratesIdRenewal,
}

enum VisaApplication { newApplication, renewal }

class VisaInput {
  const VisaInput({
    required this.category,
    this.application = VisaApplication.newApplication,
    this.persons = 1,
    this.eidValidityYears = 2,
    this.insideUae = true,
    this.includeInsurance = true,
    this.employerPays = true,
    required this.unitCosts,
  });

  final VisaCategory category;
  final VisaApplication application;
  final int persons;
  final int eidValidityYears;

  /// Applicant already in the UAE on a visit/other visa (needs a status
  /// change instead of entering from abroad on the entry permit alone).
  final bool insideUae;
  final bool includeInsurance;

  /// Employment visas: UAE Labour Law requires the employer to bear
  /// recruitment and residence costs.
  final bool employerPays;

  /// Editable per-person cost of each line item (AED).
  final Map<VisaCostItem, double?> unitCosts;
}

class VisaLine {
  const VisaLine(this.item, this.unitCost, this.quantity);
  final VisaCostItem item;
  final double unitCost;

  /// Persons x (years for the per-year Emirates ID fee).
  final int quantity;
  double get total => unitCost * quantity;
}

class VisaResult {
  const VisaResult({
    required this.lines,
    required this.visaCosts,
    required this.emiratesIdCosts,
    required this.medicalCosts,
    required this.otherCosts,
    required this.total,
    required this.payableByYou,
    required this.persons,
  });

  final List<VisaLine> lines;
  final double visaCosts;
  final double emiratesIdCosts;
  final double medicalCosts;
  final double otherCosts;
  final double total;
  final double payableByYou;
  final int persons;

  double get perPerson => safeDiv(total, persons.toDouble());
}

class VisaCalculator {
  const VisaCalculator();

  /// Which items apply to a scenario. Children under 18 are generally exempt
  /// from the residency medical fitness test, so it is not included for the
  /// child category by default.
  static List<VisaCostItem> itemsFor(VisaInput i) {
    if (i.category == VisaCategory.emiratesIdRenewal) {
      return const [
        VisaCostItem.emiratesIdPerYear,
        VisaCostItem.emiratesIdService,
        VisaCostItem.typingServiceFees,
      ];
    }
    final isRenewal = i.category == VisaCategory.residenceRenewal ||
        i.application == VisaApplication.renewal;
    return [
      if (!isRenewal) VisaCostItem.entryPermit,
      if (!isRenewal && i.insideUae) VisaCostItem.statusChange,
      VisaCostItem.residenceVisa,
      VisaCostItem.emiratesIdPerYear,
      VisaCostItem.emiratesIdService,
      if (i.category != VisaCategory.child) VisaCostItem.medicalExam,
      VisaCostItem.typingServiceFees,
      if (i.includeInsurance) VisaCostItem.healthInsurance,
    ];
  }

  VisaResult calculate(VisaInput i) {
    if (i.persons < 1 || i.persons > 20) {
      throw ValidationException('persons', InputIssue.percentOutOfRange);
    }
    if (i.eidValidityYears < 1 || i.eidValidityYears > 10) {
      throw ValidationException('eidValidityYears', InputIssue.percentOutOfRange);
    }
    final lines = <VisaLine>[];
    for (final item in itemsFor(i)) {
      final unit = requireNonNegative(item.name, i.unitCosts[item]);
      final qty = item == VisaCostItem.emiratesIdPerYear
          ? i.persons * i.eidValidityYears
          : i.persons;
      lines.add(VisaLine(item, unit, qty));
    }
    double sum(Set<VisaCostItem> items) => lines
        .where((l) => items.contains(l.item))
        .fold(0.0, (a, l) => a + l.total);

    final visa = sum({
      VisaCostItem.entryPermit,
      VisaCostItem.statusChange,
      VisaCostItem.residenceVisa,
    });
    final eid = sum({VisaCostItem.emiratesIdPerYear, VisaCostItem.emiratesIdService});
    final medical = sum({VisaCostItem.medicalExam});
    final other = sum({VisaCostItem.typingServiceFees, VisaCostItem.healthInsurance});
    final total = visa + eid + medical + other;
    final employerCovered = i.category == VisaCategory.employment && i.employerPays;

    return VisaResult(
      lines: lines,
      visaCosts: round2(visa),
      emiratesIdCosts: round2(eid),
      medicalCosts: round2(medical),
      otherCosts: round2(other),
      total: round2(total),
      payableByYou: employerCovered ? 0 : round2(total),
      persons: i.persons,
    );
  }
}
