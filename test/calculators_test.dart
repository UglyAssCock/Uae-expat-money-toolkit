import 'package:expatmoneytoolkit/core/format.dart';
import 'package:expatmoneytoolkit/data/reference_data.dart';
import 'package:expatmoneytoolkit/domain/common.dart';
import 'package:expatmoneytoolkit/domain/cost_of_living.dart';
import 'package:expatmoneytoolkit/domain/emirate_compare.dart';
import 'package:expatmoneytoolkit/domain/first30.dart';
import 'package:expatmoneytoolkit/domain/planner.dart';
import 'package:expatmoneytoolkit/domain/rent.dart';
import 'package:expatmoneytoolkit/domain/salary.dart';
import 'package:expatmoneytoolkit/domain/visa.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Salary', () {
    const calc = SalaryCalculator();

    test('gross, take-home and shares', () {
      final r = calc.calculate(const SalaryInput(
        basic: 6000,
        housing: 3000,
        transport: 800,
        food: 200,
        otherDeductions: 500,
      ));
      expect(r.gross, 10000);
      expect(r.allowances, 4000);
      expect(r.net, 9500);
      expect(r.annualGross, 120000);
      expect(r.annualNet, 114000);
      expect(r.basicPct, closeTo(60, 1e-9));
      expect(r.allowancesPct, closeTo(40, 1e-9));
    });

    test('no deductions are assumed by default', () {
      final r = calc.calculate(const SalaryInput(basic: 5000));
      expect(r.totalDeductions, 0);
      expect(r.net, 5000);
    });

    test('pension as a percentage of basic', () {
      final r = calc.calculate(const SalaryInput(
        basic: 10000,
        housing: 5000,
        pensionMode: PensionMode.percentOfBasic,
        pensionValue: 11,
      ));
      expect(r.pension, 1100);
      expect(r.net, 13900);
    });

    test('negative allowance is rejected', () {
      expect(
        () => calc.calculate(const SalaryInput(basic: 5000, housing: -1)),
        throwsA(isA<ValidationException>().having((e) => e.field, 'field', 'housing')),
      );
    });

    test('job offers comparison picks highest take-home', () {
      final cmp = OfferComparison.of(const [
        JobOffer(id: 'a', name: 'A', salary: SalaryInput(basic: 8000, housing: 4000)),
        JobOffer(id: 'b', name: 'B', salary: SalaryInput(basic: 9000, housing: 4500)),
        JobOffer(id: 'c', name: 'C', salary: SalaryInput(basic: null)),
      ]);
      expect(cmp.rows.length, 2); // incomplete offer skipped
      expect(cmp.rows[cmp.bestIndex].offer.id, 'b');
      expect(cmp.rows[0].netDiffFromBest, -1500);
    });
  });

  group('Rent', () {
    const calc = RentCalculator();

    test('initial cash, deposits and first-year cost', () {
      final r = calc.calculate(const RentInput(
        annualRent: 80000,
        cheques: 4,
        securityDeposit: 4000,
        commissionPct: 5,
        vatOnCommission: true,
        registrationFee: 220,
        municipalityFeePct: 5,
        utilityDeposit: 2000,
        connectionFees: 150,
        monthlyUtilities: 400,
        monthlyCooling: 250,
        monthlyInternet: 350,
        monthlyParking: 0,
        movingCost: 1500,
        otherOneTime: 0,
      ));
      expect(r.chequeAmount, 20000);
      expect(r.monthlyRent, closeTo(6666.67, 0.01));
      expect(r.commission, 4000);
      expect(r.commissionVat, 200);
      expect(r.monthlyMunicipalityFee, closeTo(333.33, 0.01));
      expect(r.refundableDeposits, 6000);
      expect(r.nonRefundableFees, 4000 + 200 + 220 + 150);
      expect(r.oneTimeExpenses, 4570 + 1500);
      expect(r.initialCash, 20000 + 6070 + 6000);
      // Deposits are excluded from the cost of the first year.
      expect(r.firstYearCost, closeTo(80000 + (400 + 250 + 350 + 4000 / 12) * 12 + 6070, 0.05));
    });

    test('refundable deposits are not counted as expenses', () {
      final withDeposit = calc.calculate(const RentInput(annualRent: 50000, securityDeposit: 10000));
      final without = calc.calculate(const RentInput(annualRent: 50000));
      expect(withDeposit.firstYearCost, without.firstYearCost);
      expect(withDeposit.initialCash - without.initialCash, 10000);
    });

    test('defaults never carry Dubai fees into other emirates', () {
      final dubai = EmirateRentDefaults.of(Emirate.dubai);
      final ajman = EmirateRentDefaults.of(Emirate.ajman);
      expect(dubai.registration, TenancyRegistration.ejari);
      expect(ajman.registration, isNot(TenancyRegistration.ejari));
      expect(ajman.utility, isNot(UtilityProvider.dewa));
    });

    test('zero rent is rejected', () {
      expect(() => calc.calculate(const RentInput(annualRent: 0)), throwsA(isA<ValidationException>()));
    });
  });

  group('Visa', () {
    const calc = VisaCalculator();
    final costs = {for (final e in VisaEstimates.perPerson.entries) e.key: e.value as double?};

    test('family members multiply costs and EID scales with validity', () {
      final r = calc.calculate(VisaInput(
        category: VisaCategory.family,
        persons: 3,
        eidValidityYears: 2,
        insideUae: false,
        includeInsurance: false,
        unitCosts: costs,
      ));
      final p = VisaEstimates.perPerson;
      expect(r.emiratesIdCosts,
          closeTo(3 * (p[VisaCostItem.emiratesIdPerYear]! * 2 + p[VisaCostItem.emiratesIdService]!), 0.001));
      expect(r.lines.any((l) => l.item == VisaCostItem.statusChange), isFalse);
      expect(r.total, r.visaCosts + r.emiratesIdCosts + r.medicalCosts + r.otherCosts);
    });

    test('employment visa paid by employer costs the employee nothing', () {
      final r = calc.calculate(VisaInput(category: VisaCategory.employment, unitCosts: costs));
      expect(r.total, greaterThan(0));
      expect(r.payableByYou, 0);
    });

    test('Emirates ID renewal only includes ID items', () {
      final r = calc.calculate(VisaInput(category: VisaCategory.emiratesIdRenewal, unitCosts: costs));
      expect(r.visaCosts, 0);
      expect(r.medicalCosts, 0);
    });
  });

  group('Cost of living', () {
    test('totals, savings and shortfall', () {
      final values = {for (final i in CostItem.values) i: 0.0 as double?};
      values[CostItem.rent] = 5000;
      values[CostItem.groceries] = 1500;
      values[CostItem.fuel] = 500;
      final r = const CostOfLivingCalculator().calculate(values, 10000);
      expect(r.monthlyTotal, 7000);
      expect(r.annualTotal, 84000);
      expect(r.remaining, 3000);
      expect(r.savingsPct, closeTo(30, 1e-9));
      expect(r.annualSavings, 36000);
      expect(r.byGroup[CostGroup.housing], 5000);

      final short = const CostOfLivingCalculator().calculate(values, 6000);
      expect(short.hasShortfall, isTrue);
      expect(short.monthlySavings, 0);
    });

    test('presets scale with standard and emirate; no school fees without children', () {
      Map<CostItem, double> p(LivingStandard s, Emirate e, Household h) => CostOfLivingPresets.defaults(
            emirate: e,
            household: h,
            accommodation: Accommodation.oneBed,
            standard: s,
          );
      double sum(Map<CostItem, double> m) => m.values.fold(0, (a, b) => a + b);
      const single = Household(1, 0);
      expect(sum(p(LivingStandard.budget, Emirate.dubai, single)),
          lessThan(sum(p(LivingStandard.premium, Emirate.dubai, single))));
      expect(p(LivingStandard.comfortable, Emirate.dubai, single)[CostItem.schoolFees], 0);
      expect(p(LivingStandard.comfortable, Emirate.dubai, const Household(2, 2))[CostItem.schoolFees],
          greaterThan(0));
      expect(p(LivingStandard.comfortable, Emirate.sharjah, single)[CostItem.salik], 0);
    });
  });

  group('Planner', () {
    test('monthly budget', () {
      final r = const BudgetCalculator().calculate(12000, {
        BudgetCategory.housing: 5000,
        BudgetCategory.food: 2000,
        BudgetCategory.transport: 1000,
      });
      expect(r.totalExpenses, 8000);
      expect(r.remaining, 4000);
      expect(r.savingsPct, closeTo(33.333, 0.001));
      expect(r.shares[BudgetCategory.housing], closeTo(41.667, 0.001));
      expect(r.isDeficit, isFalse);
    });

    test('budget requires income (no division by zero)', () {
      expect(() => const BudgetCalculator().calculate(0, const {}), throwsA(isA<ValidationException>()));
    });

    test('emergency fund for 3, 6 and 12 months', () {
      const c = EmergencyFundCalculator();
      expect(c.calculate(monthlyExpenses: 5000, months: 3).target, 15000);
      final six = c.calculate(monthlyExpenses: 5000, months: 6, currentSavings: 10000, monthlySaving: 2000);
      expect(six.target, 30000);
      expect(six.gap, 20000);
      expect(six.monthsToTarget, 10);
      expect(c.calculate(monthlyExpenses: 5000, months: 12).target, 60000);
      expect(c.calculate(monthlyExpenses: 1000, months: 3).monthsToTarget, isNull);
    });

    test('savings goal remaining, months and completion date', () {
      final r = const SavingsGoalCalculator().calculate(
        target: 50000,
        current: 10000,
        monthlyContribution: 3000,
        targetDate: DateTime(2027, 12, 15),
        today: DateTime(2026, 12, 15),
      );
      expect(r.remaining, 40000);
      expect(r.monthsNeeded, 14);
      expect(r.completionDate, DateTime.utc(2028, 2, 15));
      expect(r.monthsToDeadline, 12);
      expect(r.requiredMonthly, closeTo(3333.33, 0.01));
      expect(r.progressPct, 20);
    });

    test('savings goal already reached', () {
      final r = const SavingsGoalCalculator()
          .calculate(target: 1000, current: 2000, today: DateTime(2026, 1, 1));
      expect(r.remaining, 0);
      expect(r.monthsNeeded, 0);
      expect(r.progressPct, 100);
    });

    test('remittance totals and effective rate', () {
      final r = const RemittanceCalculator().calculate(amountAed: 1000, rate: 22.5, fixedFee: 15, feePct: 0);
      expect(r.totalAed, 1015);
      expect(r.received, 22500);
      expect(r.effectiveRate, closeTo(22500 / 1015, 1e-9));
    });

    test('first 30 days separates emergency reserve and tracks paid items', () {
      final r = const First30Calculator().calculate({
        First30Item.initialRent: const First30Entry(amount: 10000, paid: true),
        First30Item.food: const First30Entry(amount: 1000),
        First30Item.emergencyMoney: const First30Entry(amount: 5000),
      }, contingencyPct: 10);
      expect(r.firstMonthCost, 11000);
      expect(r.emergencyReserve, 5000);
      expect(r.minimumStartingFunds, 16000);
      expect(r.contingency, 1100);
      expect(r.recommendedArrivalBudget, 17100);
      expect(r.paidTotal, 10000);
      expect(r.remainingToPay, 6000);
      expect(r.paidCount, 1);
    });
  });

  group('Emirate comparison', () {
    test('identifies lowest and highest under user figures', () {
      final r = const EmirateComparator().compare({
        Emirate.dubai: {CompareCategory.rent: 7000, CompareCategory.groceries: 1500},
        Emirate.sharjah: {CompareCategory.rent: 3500, CompareCategory.groceries: 1300},
        Emirate.abuDhabi: {CompareCategory.rent: 6000, CompareCategory.groceries: 1450},
      });
      expect(r.rows[r.lowestIndex].emirate, Emirate.sharjah);
      expect(r.rows[r.highestIndex].emirate, Emirate.dubai);
      expect(r.spread, 3700);
    });

    test('needs at least two emirates', () {
      expect(() => const EmirateComparator().compare({Emirate.dubai: {}}), throwsA(isA<ValidationException>()));
    });
  });

  group('Formatting and parsing', () {
    test('AED formatting in English and Arabic', () {
      expect(Fmt('en').aed(7500), 'AED 7,500.00');
      expect(Fmt('ar').aed(7500), '7,500.00 درهم');
    });

    test('parses grouping separators and Arabic-Indic digits', () {
      expect(parseAmount('7,500.50'), 7500.5);
      expect(parseAmount('٧٥٠٠'), 7500);
      expect(parseAmount(''), isNull);
      expect(parseAmount('abc'), isNull);
    });

    test('safe division never returns NaN', () {
      expect(safeDiv(5, 0), 0);
    });
  });
}
