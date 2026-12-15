import 'package:expatmoneytoolkit/domain/common.dart';
import 'package:expatmoneytoolkit/domain/gratuity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calc = GratuityCalculator();
  DateTime d(int y, int m, int day) => DateTime(y, m, day);

  /// Inclusive service days helper mirroring the engine.
  int days(DateTime a, DateTime b) => daysBetween(a, b) + 1;

  group('Federal (UAE Labour Law)', () {
    test('exactly three years: 21 days per year on basic / 30', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2021, 1, 1),
        end: d(2023, 12, 31), // 1095 days, no leap day
      ));
      expect(r.serviceDays, 1095);
      expect(r.eligible, isTrue);
      expect(r.dailyWage, closeTo(333.3333, 0.001));
      expect(r.gratuity, closeTo(21000, 0.01));
      expect(r.additionalAmount, 0);
      expect(r.capApplied, isFalse);
    });

    test('less than one year is not eligible', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 8000,
        start: d(2024, 1, 1),
        end: d(2024, 11, 30),
      ));
      expect(r.eligible, isFalse);
      expect(r.gratuity, 0);
      expect(r.notes.first, GratuityNote.notEligibleUnderOneYear);
    });

    test('partial year is pro-rated after the first year', () {
      final start = d(2021, 1, 1);
      final end = d(2022, 7, 1);
      final r = calc.calculate(GratuityInput(basicMonthly: 10000, start: start, end: end));
      final n = days(start, end);
      expect(n, 547);
      expect(r.gratuity, closeTo(10000 / 30 * 21 * n / 365, 0.01));
    });

    test('service beyond five years uses 30 days per extra year', () {
      final start = d(2014, 1, 1);
      final end = d(2023, 12, 31);
      final r = calc.calculate(GratuityInput(basicMonthly: 9000, start: start, end: end));
      final years = days(start, end) / 365;
      final daily = 9000 / 30;
      expect(r.firstPeriodYears, 5);
      expect(r.additionalYears, closeTo(years - 5, 1e-9));
      expect(r.firstPeriodAmount, closeTo(daily * 21 * 5, 0.01));
      expect(r.gratuity, closeTo(daily * 21 * 5 + daily * 30 * (years - 5), 0.01));
    });

    test('total is capped at two years of basic wage', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(1990, 1, 1),
        end: d(2023, 12, 31),
      ));
      expect(r.capApplied, isTrue);
      expect(r.cap, 240000);
      expect(r.gratuity, 240000);
      expect(r.uncappedGratuity, greaterThan(240000));
    });

    test('calendar-year daily wage basis', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2021, 1, 1),
        end: d(2023, 12, 31),
        dailyWageBasis: DailyWageBasis.calendarYear,
      ));
      expect(r.dailyWage, closeTo(10000 * 12 / 365, 1e-9));
      expect(r.gratuity, closeTo(10000 * 12 / 365 * 21 * 3, 0.01));
    });

    test('part-time is proportional to contracted hours', () {
      final full = calc.calculate(GratuityInput(
          basicMonthly: 10000, start: d(2021, 1, 1), end: d(2023, 12, 31)));
      final half = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2021, 1, 1),
        end: d(2023, 12, 31),
        employmentType: EmploymentType.partTime,
        partTimePercent: 50,
      ));
      expect(half.gratuity, closeTo(full.gratuity / 2, 0.01));
    });

    test('unpaid absence days are excluded from service', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2021, 1, 1),
        end: d(2023, 12, 31),
        unpaidAbsenceDays: 95,
      ));
      expect(r.serviceDays, 1000);
      expect(r.notes, contains(GratuityNote.unpaidAbsenceExcluded));
    });

    test('alternative savings scheme splits gratuity and contributions', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2021, 1, 1),
        end: d(2023, 12, 31),
        altSchemeCovered: true,
        altSchemeJoinDate: d(2022, 1, 1),
      ));
      // One year before joining -> 21 days; two years in the scheme at 5.83%.
      expect(r.gratuity, closeTo(10000 / 30 * 21 * 1, 0.01));
      expect(r.schemeYears, closeTo(730 / 365, 1e-9));
      expect(r.schemeContributions, closeTo(10000 * 12 * 2 * 0.0583, 0.01));
    });

    test('scheme join date outside service is rejected', () {
      expect(
        () => calc.calculate(GratuityInput(
          basicMonthly: 10000,
          start: d(2021, 1, 1),
          end: d(2023, 12, 31),
          altSchemeCovered: true,
          altSchemeJoinDate: d(2025, 1, 1),
        )),
        throwsA(isA<ValidationException>()
            .having((e) => e.issue, 'issue', InputIssue.dateOutsideService)),
      );
    });
  });

  group('DIFC', () {
    test('service after February 2020 is funded by DEWS contributions', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2021, 1, 1),
        end: d(2023, 12, 31),
        jurisdiction: Jurisdiction.difc,
      ));
      expect(r.gratuity, 0);
      expect(r.schemeContributions, closeTo(10000 * 12 * 3 * 0.0583, 0.01));
      expect(r.cap, isNull);
    });

    test('pre-DEWS service accrues gratuity', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2018, 2, 1),
        end: d(2022, 1, 31),
        jurisdiction: Jurisdiction.difc,
      ));
      final preYears = daysBetween(d(2018, 2, 1), d(2020, 2, 1)) / 365;
      expect(r.gratuity, closeTo(10000 / 30 * 21 * preYears, 0.01));
      expect(r.schemeContributions, greaterThan(0));
    });
  });

  group('ADGM', () {
    test('no two-year cap is applied', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(1990, 1, 1),
        end: d(2023, 12, 31),
        jurisdiction: Jurisdiction.adgm,
      ));
      expect(r.cap, isNull);
      expect(r.gratuity, greaterThan(240000));
    });

    test('employer scheme replaces gratuity', () {
      final r = calc.calculate(GratuityInput(
        basicMonthly: 10000,
        start: d(2020, 1, 1),
        end: d(2023, 12, 31),
        jurisdiction: Jurisdiction.adgm,
        adgmEmployerScheme: true,
      ));
      expect(r.gratuity, 0);
      expect(r.notes, contains(GratuityNote.adgmSchemeInstead));
    });
  });

  group('validation', () {
    test('missing salary', () {
      expect(
        () => calc.calculate(GratuityInput(basicMonthly: null, start: d(2020, 1, 1), end: d(2021, 1, 1))),
        throwsA(isA<ValidationException>().having((e) => e.issue, 'issue', InputIssue.required)),
      );
    });
    test('zero salary', () {
      expect(
        () => calc.calculate(GratuityInput(basicMonthly: 0, start: d(2020, 1, 1), end: d(2021, 1, 1))),
        throwsA(isA<ValidationException>().having((e) => e.issue, 'issue', InputIssue.mustBePositive)),
      );
    });
    test('end before start', () {
      expect(
        () => calc.calculate(GratuityInput(basicMonthly: 5000, start: d(2022, 1, 1), end: d(2021, 1, 1))),
        throwsA(isA<ValidationException>().having((e) => e.issue, 'issue', InputIssue.endBeforeStart)),
      );
    });
  });
}
