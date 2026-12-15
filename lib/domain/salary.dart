import 'common.dart';

/// How an optional pension contribution is expressed.
enum PensionMode { none, percentOfBasic, fixedAmount }

class SalaryInput {
  const SalaryInput({
    this.basic,
    this.housing,
    this.transport,
    this.food,
    this.otherAllowances,
    this.otherDeductions,
    this.pensionMode = PensionMode.none,
    this.pensionValue,
  });

  final double? basic;
  final double? housing;
  final double? transport;
  final double? food;
  final double? otherAllowances;

  /// Any monthly deductions (loan repayments, salary advances, fines, etc.).
  final double? otherDeductions;

  /// Optional employee pension contribution. Only some employees have one
  /// (for example UAE and GCC nationals registered with a pension authority),
  /// so it is entirely user-controlled.
  final PensionMode pensionMode;
  final double? pensionValue;

  Map<String, Object?> toJson() => {
        'basic': basic,
        'housing': housing,
        'transport': transport,
        'food': food,
        'otherAllowances': otherAllowances,
        'otherDeductions': otherDeductions,
        'pensionMode': pensionMode.name,
        'pensionValue': pensionValue,
      };

  factory SalaryInput.fromJson(Map<String, Object?> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    return SalaryInput(
      basic: d('basic'),
      housing: d('housing'),
      transport: d('transport'),
      food: d('food'),
      otherAllowances: d('otherAllowances'),
      otherDeductions: d('otherDeductions'),
      pensionMode: PensionMode.values.firstWhere(
        (m) => m.name == j['pensionMode'],
        orElse: () => PensionMode.none,
      ),
      pensionValue: d('pensionValue'),
    );
  }
}

class SalaryResult {
  const SalaryResult({
    required this.basic,
    required this.allowances,
    required this.gross,
    required this.pension,
    required this.otherDeductions,
    required this.totalDeductions,
    required this.net,
    required this.basicPct,
    required this.allowancesPct,
    required this.lines,
  });

  final double basic;
  final double allowances;
  final double gross;
  final double pension;
  final double otherDeductions;
  final double totalDeductions;
  final double net;
  final double basicPct;
  final double allowancesPct;
  final List<BreakdownLine> lines;

  double get annualGross => gross * 12;
  double get annualNet => net * 12;
}

class SalaryCalculator {
  const SalaryCalculator();

  SalaryResult calculate(SalaryInput i) {
    final basic = requireNonNegative('basic', i.basic, required: true);
    final housing = requireNonNegative('housing', i.housing);
    final transport = requireNonNegative('transport', i.transport);
    final food = requireNonNegative('food', i.food);
    final other = requireNonNegative('otherAllowances', i.otherAllowances);
    final deductions = requireNonNegative('otherDeductions', i.otherDeductions);

    final allowances = housing + transport + food + other;
    final gross = basic + allowances;
    if (gross <= 0) throw ValidationException('basic', InputIssue.mustBePositive);

    final pension = switch (i.pensionMode) {
      PensionMode.none => 0.0,
      PensionMode.percentOfBasic =>
        basic * requirePercent('pensionValue', i.pensionValue) / 100,
      PensionMode.fixedAmount =>
        requireNonNegative('pensionValue', i.pensionValue),
    };
    final totalDeductions = pension + deductions;
    final net = gross - totalDeductions;

    return SalaryResult(
      basic: basic,
      allowances: allowances,
      gross: round2(gross),
      pension: round2(pension),
      otherDeductions: deductions,
      totalDeductions: round2(totalDeductions),
      net: round2(net),
      basicPct: safeDiv(basic, gross) * 100,
      allowancesPct: safeDiv(allowances, gross) * 100,
      lines: [
        BreakdownLine('basic', basic),
        BreakdownLine('housing', housing),
        BreakdownLine('transport', transport),
        BreakdownLine('food', food),
        BreakdownLine('otherAllowances', other),
        BreakdownLine('gross', gross, isTotal: true),
        BreakdownLine('pension', -pension),
        BreakdownLine('otherDeductions', -deductions),
        BreakdownLine('net', net, isTotal: true),
      ],
    );
  }
}

/// A saved job offer for comparison.
class JobOffer {
  const JobOffer({required this.id, required this.name, required this.salary});

  final String id;
  final String name;
  final SalaryInput salary;

  Map<String, Object?> toJson() =>
      {'id': id, 'name': name, 'salary': salary.toJson()};

  factory JobOffer.fromJson(Map<String, Object?> j) => JobOffer(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        salary: SalaryInput.fromJson(
            (j['salary'] as Map?)?.cast<String, Object?>() ?? const {}),
      );
}

class OfferComparisonRow {
  const OfferComparisonRow(this.offer, this.result, this.netDiffFromBest);
  final JobOffer offer;
  final SalaryResult result;

  /// Monthly take-home difference versus the highest take-home offer (<= 0).
  final double netDiffFromBest;
}

class OfferComparison {
  const OfferComparison(this.rows, this.bestIndex);
  final List<OfferComparisonRow> rows;
  final int bestIndex;

  /// Compares valid offers by estimated take-home pay. Offers that fail
  /// validation are skipped.
  factory OfferComparison.of(List<JobOffer> offers) {
    const calc = SalaryCalculator();
    final valid = <(JobOffer, SalaryResult)>[];
    for (final o in offers) {
      try {
        valid.add((o, calc.calculate(o.salary)));
      } on ValidationException {
        // skip incomplete offers
      }
    }
    if (valid.isEmpty) return const OfferComparison([], -1);
    var best = 0;
    for (var k = 1; k < valid.length; k++) {
      if (valid[k].$2.net > valid[best].$2.net) best = k;
    }
    final bestNet = valid[best].$2.net;
    return OfferComparison(
      [
        for (final v in valid)
          OfferComparisonRow(v.$1, v.$2, round2(v.$2.net - bestNet)),
      ],
      best,
    );
  }
}
