import 'dart:math' as math;

import 'common.dart';

/// UAE VAT rate applied to agency commission (services are standard-rated).
const double kVatPct = 5;

class RentInput {
  const RentInput({
    this.annualRent,
    this.cheques = 1,
    this.securityDeposit,
    this.commissionPct,
    this.vatOnCommission = true,
    this.registrationFee,
    this.municipalityFeePct,
    this.utilityDeposit,
    this.connectionFees,
    this.monthlyUtilities,
    this.monthlyCooling,
    this.monthlyInternet,
    this.monthlyParking,
    this.movingCost,
    this.otherOneTime,
  });

  final double? annualRent;
  final int cheques;

  /// Refundable security deposit (AED).
  final double? securityDeposit;

  /// Agency commission as % of annual rent.
  final double? commissionPct;
  final bool vatOnCommission;

  /// Tenancy registration (Ejari / Tawtheeq / attestation), non-refundable.
  final double? registrationFee;

  /// Municipality / housing fee as % of annual rent, typically billed monthly
  /// with the utility bill.
  final double? municipalityFeePct;

  /// Refundable utility deposit.
  final double? utilityDeposit;

  /// Non-refundable utility connection / activation fees.
  final double? connectionFees;
  final double? monthlyUtilities;
  final double? monthlyCooling;
  final double? monthlyInternet;
  final double? monthlyParking;
  final double? movingCost;
  final double? otherOneTime;
}

class RentResult {
  const RentResult({
    required this.annualRent,
    required this.monthlyRent,
    required this.chequeAmount,
    required this.monthlyRecurring,
    required this.monthlyMunicipalityFee,
    required this.commission,
    required this.commissionVat,
    required this.oneTimeExpenses,
    required this.refundableDeposits,
    required this.nonRefundableFees,
    required this.initialCash,
    required this.firstYearCost,
  });

  final double annualRent;
  final double monthlyRent;

  /// Amount of each rent cheque (the first is due upfront).
  final double chequeAmount;

  /// Recurring monthly costs excluding rent.
  final double monthlyRecurring;
  final double monthlyMunicipalityFee;
  final double commission;
  final double commissionVat;

  /// All one-time non-refundable costs (fees + moving + other).
  final double oneTimeExpenses;
  final double refundableDeposits;

  /// Fees only (commission, VAT, registration, connection), excluding moving.
  final double nonRefundableFees;

  /// Cash needed at move-in: first cheque + one-time costs + deposits.
  final double initialCash;

  /// True cost of the first year: rent + 12 months of recurring costs +
  /// one-time costs. Refundable deposits are excluded.
  final double firstYearCost;

  double get monthlyAllIn => monthlyRent + monthlyRecurring;
}

class RentCalculator {
  const RentCalculator();

  RentResult calculate(RentInput i) {
    final rent = requirePositive('annualRent', i.annualRent);
    if (i.cheques < 1 || i.cheques > 12) {
      throw ValidationException('cheques', InputIssue.percentOutOfRange);
    }
    final deposit = requireNonNegative('securityDeposit', i.securityDeposit);
    final commissionPct = requirePercent('commissionPct', i.commissionPct);
    final registration = requireNonNegative('registrationFee', i.registrationFee);
    final muniPct = requirePercent('municipalityFeePct', i.municipalityFeePct);
    final utilityDeposit = requireNonNegative('utilityDeposit', i.utilityDeposit);
    final connection = requireNonNegative('connectionFees', i.connectionFees);
    final utilities = requireNonNegative('monthlyUtilities', i.monthlyUtilities);
    final cooling = requireNonNegative('monthlyCooling', i.monthlyCooling);
    final internet = requireNonNegative('monthlyInternet', i.monthlyInternet);
    final parking = requireNonNegative('monthlyParking', i.monthlyParking);
    final moving = requireNonNegative('movingCost', i.movingCost);
    final other = requireNonNegative('otherOneTime', i.otherOneTime);

    final commission = rent * commissionPct / 100;
    final vat = i.vatOnCommission ? commission * kVatPct / 100 : 0.0;
    final muniMonthly = rent * muniPct / 100 / 12;
    final monthlyRecurring = utilities + cooling + internet + parking + muniMonthly;
    final fees = commission + vat + registration + connection;
    final oneTime = fees + moving + other;
    final refundable = deposit + utilityDeposit;
    final cheque = rent / math.max(1, i.cheques);

    return RentResult(
      annualRent: rent,
      monthlyRent: round2(rent / 12),
      chequeAmount: round2(cheque),
      monthlyRecurring: round2(monthlyRecurring),
      monthlyMunicipalityFee: round2(muniMonthly),
      commission: round2(commission),
      commissionVat: round2(vat),
      oneTimeExpenses: round2(oneTime),
      refundableDeposits: round2(refundable),
      nonRefundableFees: round2(fees),
      initialCash: round2(cheque + oneTime + refundable),
      firstYearCost: round2(rent + monthlyRecurring * 12 + oneTime),
    );
  }
}
