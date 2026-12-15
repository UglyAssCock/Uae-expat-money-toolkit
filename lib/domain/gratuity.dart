import 'dart:math' as math;

import '../data/legal_rules.dart';
import 'common.dart';

enum Jurisdiction { federal, difc, adgm }

enum EmploymentType { fullTime, partTime }

/// How the daily basic wage is derived from the monthly basic wage.
enum DailyWageBasis {
  /// Monthly basic / 30 (common MOHRE practice).
  thirtyDays,

  /// Monthly basic x 12 / 365.
  calendarYear,
}

/// Notes shown under the result; the UI localizes each code.
enum GratuityNote {
  notEligibleUnderOneYear,
  capApplied,
  partTimeProRata,
  basicWageOnly,
  altSchemeSplit,
  altSchemeReturnsExcluded,
  difcDewsSplit,
  difcPreDewsAtCurrentWage,
  adgmNoCap,
  adgmSchemeInstead,
  preLawResignationRules,
  unpaidAbsenceExcluded,
}

class GratuityInput {
  const GratuityInput({
    required this.basicMonthly,
    required this.start,
    required this.end,
    this.jurisdiction = Jurisdiction.federal,
    this.employmentType = EmploymentType.fullTime,
    this.partTimePercent = 100,
    this.unpaidAbsenceDays = 0,
    this.altSchemeCovered = false,
    this.altSchemeJoinDate,
    this.adgmEmployerScheme = false,
    this.dailyWageBasis = DailyWageBasis.thirtyDays,
  });

  final double? basicMonthly;
  final DateTime? start;
  final DateTime? end;
  final Jurisdiction jurisdiction;
  final EmploymentType employmentType;

  /// Contracted hours as a % of full-time (part-time only).
  final double partTimePercent;
  final int unpaidAbsenceDays;

  /// Federal: employee enrolled in the alternative savings scheme.
  final bool altSchemeCovered;
  final DateTime? altSchemeJoinDate;

  /// ADGM: employer pays into a pension/savings scheme instead of gratuity.
  final bool adgmEmployerScheme;
  final DailyWageBasis dailyWageBasis;
}

class GratuityResult {
  const GratuityResult({
    required this.serviceDays,
    required this.serviceYears,
    required this.period,
    required this.eligible,
    required this.dailyWage,
    required this.firstPeriodYears,
    required this.firstPeriodAmount,
    required this.additionalYears,
    required this.additionalAmount,
    required this.uncappedGratuity,
    required this.cap,
    required this.capApplied,
    required this.gratuity,
    required this.schemeContributions,
    required this.schemeYears,
    required this.notes,
  });

  /// Counted service days (after excluding unpaid absence).
  final int serviceDays;
  final double serviceYears;
  final PeriodParts period;
  final bool eligible;
  final double dailyWage;

  /// Years (fractional) counted at 21 days and the resulting amount.
  final double firstPeriodYears;
  final double firstPeriodAmount;

  /// Years (fractional) counted at 30 days and the resulting amount.
  final double additionalYears;
  final double additionalAmount;
  final double uncappedGratuity;

  /// Applicable maximum, or null when no cap applies.
  final double? cap;
  final bool capApplied;

  /// Statutory gratuity payable for the period not covered by a scheme.
  final double gratuity;

  /// Estimated employer contributions to a savings scheme (DEWS, federal
  /// alternative scheme), before investment returns.
  final double schemeContributions;
  final double schemeYears;
  final List<GratuityNote> notes;

  double get totalEstimatedBenefit => gratuity + schemeContributions;
}

class GratuityCalculator {
  const GratuityCalculator();

  static const int _daysInYear = 365;

  GratuityResult calculate(GratuityInput input) {
    final basic = requirePositive('basicMonthly', input.basicMonthly);
    final start = input.start;
    final end = input.end;
    if (start == null) throw ValidationException('start', InputIssue.required);
    if (end == null) throw ValidationException('end', InputIssue.required);
    if (dateOnly(end).isBefore(dateOnly(start))) {
      throw ValidationException('end', InputIssue.endBeforeStart);
    }
    if (input.unpaidAbsenceDays < 0) {
      throw ValidationException('unpaidAbsenceDays', InputIssue.negative);
    }
    final partPct = input.employmentType == EmploymentType.partTime
        ? input.partTimePercent
        : 100.0;
    if (partPct <= 0 || partPct > 100) {
      throw ValidationException('partTimePercent', InputIssue.percentOutOfRange);
    }
    final factor = partPct / 100;

    // Inclusive of the last working day.
    final grossDays = daysBetween(start, end) + 1;
    final serviceDays = math.max(0, grossDays - input.unpaidAbsenceDays);
    final years = serviceDays / _daysInYear;
    final period = PeriodParts.between(
      start,
      dateOnly(end).add(const Duration(days: 1)),
    );

    final daily = input.dailyWageBasis == DailyWageBasis.thirtyDays
        ? basic / 30
        : basic * 12 / _daysInYear;

    final notes = <GratuityNote>[GratuityNote.basicWageOnly];
    if (input.unpaidAbsenceDays > 0) notes.add(GratuityNote.unpaidAbsenceExcluded);
    if (factor < 1) notes.add(GratuityNote.partTimeProRata);

    switch (input.jurisdiction) {
      case Jurisdiction.federal:
        return _federal(input, basic, daily, factor, start, end, serviceDays,
            years, period, notes);
      case Jurisdiction.difc:
        return _difc(basic, daily, factor, start, end, serviceDays, years,
            period, notes);
      case Jurisdiction.adgm:
        return _adgm(input, daily, factor, serviceDays, years, period, notes);
    }
  }

  /// Splits [years] of service into the 21-day and 30-day bands, where
  /// [alreadyServed] years have been completed before this span starts.
  static (double, double) _bands(double years, double alreadyServed,
      int firstPeriodYears) {
    final firstRemaining =
        math.max(0.0, firstPeriodYears - alreadyServed).toDouble();
    final first = math.min(years, firstRemaining);
    final after = math.max(0.0, years - first);
    return (first, after);
  }

  GratuityResult _federal(
    GratuityInput input,
    double basic,
    double daily,
    double factor,
    DateTime start,
    DateTime end,
    int serviceDays,
    double years,
    PeriodParts period,
    List<GratuityNote> notes,
  ) {
    final eligible = years >= FederalGratuityRules.minimumServiceYears;

    // Years of service attracting statutory gratuity (all service unless the
    // employee moved into the alternative savings scheme).
    var gratuityYears = years;
    var schemeYears = 0.0;
    var schemeContrib = 0.0;
    if (input.altSchemeCovered) {
      final join = input.altSchemeJoinDate;
      if (join == null) {
        throw ValidationException('altSchemeJoinDate', InputIssue.required);
      }
      if (dateOnly(join).isBefore(dateOnly(start)) ||
          dateOnly(join).isAfter(dateOnly(end))) {
        throw ValidationException(
            'altSchemeJoinDate', InputIssue.dateOutsideService);
      }
      final preDays = daysBetween(start, join);
      gratuityYears =
          math.min(years, math.max(0, preDays) / _daysInYear).toDouble();
      schemeYears = math.max(0.0, years - gratuityYears);
      final (under5, over5) = _bands(
          schemeYears, gratuityYears, FederalGratuityRules.firstPeriodYears);
      schemeContrib = basic *
          factor *
          12 *
          (under5 * AlternativeSchemeRules.ratePctUnderFiveYears / 100 +
              over5 * AlternativeSchemeRules.ratePctFiveYearsPlus / 100);
      notes
        ..add(GratuityNote.altSchemeSplit)
        ..add(GratuityNote.altSchemeReturnsExcluded);
    }

    final (firstY, afterY) =
        _bands(gratuityYears, 0, FederalGratuityRules.firstPeriodYears);
    final firstAmt =
        daily * FederalGratuityRules.daysPerYearFirstPeriod * firstY * factor;
    final afterAmt =
        daily * FederalGratuityRules.daysPerYearAfter * afterY * factor;
    final uncapped = firstAmt + afterAmt;
    final cap = basic * FederalGratuityRules.capMonthsOfBasic * factor;
    final capApplied = eligible && uncapped > cap;
    final gratuity = eligible ? math.min(uncapped, cap) : 0.0;

    if (!eligible) notes.insert(0, GratuityNote.notEligibleUnderOneYear);
    if (capApplied) notes.add(GratuityNote.capApplied);
    if (dateOnly(start).isBefore(FederalGratuityRules.lawEffectiveDate)) {
      notes.add(GratuityNote.preLawResignationRules);
    }

    return GratuityResult(
      serviceDays: serviceDays,
      serviceYears: years,
      period: period,
      eligible: eligible,
      dailyWage: daily,
      firstPeriodYears: firstY,
      firstPeriodAmount: round2(firstAmt),
      additionalYears: afterY,
      additionalAmount: round2(afterAmt),
      uncappedGratuity: round2(uncapped),
      cap: round2(cap),
      capApplied: capApplied,
      gratuity: round2(gratuity),
      schemeContributions: round2(schemeContrib),
      schemeYears: schemeYears,
      notes: notes,
    );
  }

  GratuityResult _difc(
    double basic,
    double daily,
    double factor,
    DateTime start,
    DateTime end,
    int serviceDays,
    double years,
    PeriodParts period,
    List<GratuityNote> notes,
  ) {
    // Service before DEWS accrues gratuity; service from DEWS start is funded
    // by monthly employer contributions.
    final dews = DifcRules.dewsStart;
    final preDays = dateOnly(start).isBefore(dews)
        ? math.min(daysBetween(start, dews), serviceDays)
        : 0;
    final preYears = math.max(0, preDays) / _daysInYear;
    final postYears = math.max(0.0, years - preYears);

    final eligible = years >= 1;
    final (firstY, afterY) = _bands(preYears, 0, DifcRules.firstPeriodYears);
    final firstAmt = daily * DifcRules.daysPerYearFirstPeriod * firstY * factor;
    final afterAmt = daily * DifcRules.daysPerYearAfter * afterY * factor;
    final gratuity = eligible ? firstAmt + afterAmt : 0.0;

    final (u5, o5) = _bands(postYears, preYears, DifcRules.firstPeriodYears);
    final contrib = basic *
        factor *
        12 *
        (u5 * DifcRules.ratePctUnderFiveYears / 100 +
            o5 * DifcRules.ratePctFiveYearsPlus / 100);

    if (!eligible && preYears > 0) {
      notes.insert(0, GratuityNote.notEligibleUnderOneYear);
    }
    notes.add(GratuityNote.difcDewsSplit);
    if (preYears > 0) notes.add(GratuityNote.difcPreDewsAtCurrentWage);
    notes.add(GratuityNote.altSchemeReturnsExcluded);

    return GratuityResult(
      serviceDays: serviceDays,
      serviceYears: years,
      period: period,
      eligible: eligible,
      dailyWage: daily,
      firstPeriodYears: firstY,
      firstPeriodAmount: round2(firstAmt),
      additionalYears: afterY,
      additionalAmount: round2(afterAmt),
      uncappedGratuity: round2(firstAmt + afterAmt),
      cap: null,
      capApplied: false,
      gratuity: round2(gratuity),
      schemeContributions: round2(contrib),
      schemeYears: postYears,
      notes: notes,
    );
  }

  GratuityResult _adgm(
    GratuityInput input,
    double daily,
    double factor,
    int serviceDays,
    double years,
    PeriodParts period,
    List<GratuityNote> notes,
  ) {
    final eligible = years >= AdgmRules.minimumServiceYears;
    final (firstY, afterY) = _bands(years, 0, AdgmRules.firstPeriodYears);
    final firstAmt = daily * AdgmRules.daysPerYearFirstPeriod * firstY * factor;
    final afterAmt = daily * AdgmRules.daysPerYearAfter * afterY * factor;
    final uncapped = firstAmt + afterAmt;
    var gratuity = eligible ? uncapped : 0.0;
    if (!eligible) notes.insert(0, GratuityNote.notEligibleUnderOneYear);
    notes.add(GratuityNote.adgmNoCap);
    if (input.adgmEmployerScheme) {
      gratuity = 0;
      notes.add(GratuityNote.adgmSchemeInstead);
    }
    return GratuityResult(
      serviceDays: serviceDays,
      serviceYears: years,
      period: period,
      eligible: eligible,
      dailyWage: daily,
      firstPeriodYears: firstY,
      firstPeriodAmount: round2(firstAmt),
      additionalYears: afterY,
      additionalAmount: round2(afterAmt),
      uncappedGratuity: round2(uncapped),
      cap: null,
      capApplied: false,
      gratuity: round2(gratuity),
      schemeContributions: 0,
      schemeYears: 0,
      notes: notes,
    );
  }
}
