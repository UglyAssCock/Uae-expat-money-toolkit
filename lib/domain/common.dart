/// Shared primitives for the calculation engine. Pure Dart: no Flutter imports,
/// so every formula can be unit-tested in isolation.
library;

/// The seven emirates.
enum Emirate {
  dubai,
  abuDhabi,
  sharjah,
  ajman,
  rasAlKhaimah,
  fujairah,
  ummAlQuwain,
}

/// Machine-readable validation problems. The UI maps each code to a
/// localized message.
enum InputIssue {
  required,
  negative,
  mustBePositive,
  endBeforeStart,
  futureStart,
  tooLarge,
  percentOutOfRange,
  dateOutsideService,
}

class ValidationException implements Exception {
  ValidationException(this.field, this.issue);
  final String field;
  final InputIssue issue;
  @override
  String toString() => 'ValidationException($field: ${issue.name})';
}

/// Upper bound for any single monetary input. Values beyond this are almost
/// certainly typing mistakes and would make results meaningless.
const double kMaxAmount = 1e12;

double requireNonNegative(String field, double? v, {bool required = false}) {
  if (v == null) {
    if (required) throw ValidationException(field, InputIssue.required);
    return 0;
  }
  if (!v.isFinite || v > kMaxAmount) {
    throw ValidationException(field, InputIssue.tooLarge);
  }
  if (v < 0) throw ValidationException(field, InputIssue.negative);
  return v;
}

double requirePositive(String field, double? v) {
  if (v == null) throw ValidationException(field, InputIssue.required);
  if (!v.isFinite || v > kMaxAmount) {
    throw ValidationException(field, InputIssue.tooLarge);
  }
  if (v <= 0) throw ValidationException(field, InputIssue.mustBePositive);
  return v;
}

double requirePercent(String field, double? v, {double max = 100}) {
  final p = requireNonNegative(field, v);
  if (p > max) throw ValidationException(field, InputIssue.percentOutOfRange);
  return p;
}

/// Division that returns 0 instead of NaN/Infinity.
double safeDiv(double a, double b) => b == 0 ? 0 : a / b;

/// Rounds to fils (2 decimals) for presentation-stable totals.
double round2(double v) => (v * 100).roundToDouble() / 100;

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Number of whole calendar days from [a] to [b] (b - a), DST-safe.
int daysBetween(DateTime a, DateTime b) =>
    dateOnly(b).difference(dateOnly(a)).inDays;

/// A labelled line in a calculation breakdown.
class BreakdownLine {
  const BreakdownLine(this.key, this.amount, {this.isTotal = false});
  final String key;
  final double amount;
  final bool isTotal;
}

/// Years / months / days split of a period, for display.
class PeriodParts {
  const PeriodParts(this.years, this.months, this.days);
  final int years;
  final int months;
  final int days;

  /// Calendar difference from [start] (inclusive) to [endExclusive].
  factory PeriodParts.between(DateTime start, DateTime endExclusive) {
    final s = dateOnly(start);
    final e = dateOnly(endExclusive);
    if (!e.isAfter(s)) return const PeriodParts(0, 0, 0);
    var years = e.year - s.year;
    var months = e.month - s.month;
    var days = e.day - s.day;
    if (days < 0) {
      months -= 1;
      final prevMonthDays = DateTime.utc(e.year, e.month, 0).day;
      days += prevMonthDays;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    return PeriodParts(years, months, days);
  }
}
