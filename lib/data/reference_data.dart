/// Editable default estimates used to pre-fill calculators.
///
/// IMPORTANT: none of the values in this file are official government fees.
/// They are typical market estimates intended only as a starting point, and
/// every field that uses them is editable in the app and labelled as an
/// estimate. Update [ReferenceData.lastReviewed] whenever you revise them.
library;

import '../domain/common.dart';

class ReferenceData {
  ReferenceData._();

  /// Date the default estimates in this file were last revised (yyyy-mm-dd).
  static const String lastReviewed = '2026-12-15';

  /// Official places to verify fees. Shown in the app's "Sources" section.
  static const officialSources = <(String, String)>[
    ('Ministry of Human Resources and Emiratisation (MOHRE)', 'https://www.mohre.gov.ae'),
    ('Federal Authority for Identity, Citizenship, Customs and Port Security (ICP)', 'https://icp.gov.ae'),
    ('General Directorate of Residency and Foreigners Affairs - Dubai (GDRFA)', 'https://gdrfad.gov.ae'),
    ('Dubai Land Department (Ejari)', 'https://dubailand.gov.ae'),
    ('Abu Dhabi Department of Municipalities and Transport (Tawtheeq)', 'https://www.dmt.gov.ae'),
    ('Dubai Electricity and Water Authority (DEWA)', 'https://www.dewa.gov.ae'),
    ('UAE Government portal', 'https://u.ae'),
  ];
}

/// Utility provider shown for an emirate (localized in the UI).
enum UtilityProvider { dewa, taqa, sewa, etihadWe }

/// Tenancy registration system shown for an emirate (localized in the UI).
enum TenancyRegistration { ejari, tawtheeq, municipalityAttestation }

enum PropertyType { studio, oneBed, twoBed, threeBed, villa, shared }

/// Default, editable estimates for the rent and moving calculator.
class EmirateRentDefaults {
  const EmirateRentDefaults({
    required this.registration,
    required this.registrationFee,
    required this.municipalityFeePct,
    required this.utility,
    required this.utilityDepositApartment,
    required this.utilityDepositVilla,
  });

  final TenancyRegistration registration;

  /// Estimated tenancy registration / attestation fee in AED (0 = unknown;
  /// the user should enter the amount they are quoted).
  final double registrationFee;

  /// Estimated municipality / housing fee as % of annual rent charged to
  /// expatriate tenants (0 = not pre-filled).
  final double municipalityFeePct;
  final UtilityProvider utility;
  final double utilityDepositApartment;
  final double utilityDepositVilla;

  static EmirateRentDefaults of(Emirate e) => switch (e) {
        Emirate.dubai => const EmirateRentDefaults(
            registration: TenancyRegistration.ejari,
            registrationFee: 220,
            municipalityFeePct: 5,
            utility: UtilityProvider.dewa,
            utilityDepositApartment: 2000,
            utilityDepositVilla: 4000,
          ),
        Emirate.abuDhabi => const EmirateRentDefaults(
            registration: TenancyRegistration.tawtheeq,
            registrationFee: 0,
            municipalityFeePct: 3,
            utility: UtilityProvider.taqa,
            utilityDepositApartment: 1000,
            utilityDepositVilla: 2000,
          ),
        Emirate.sharjah => const EmirateRentDefaults(
            registration: TenancyRegistration.municipalityAttestation,
            registrationFee: 0,
            municipalityFeePct: 4,
            utility: UtilityProvider.sewa,
            utilityDepositApartment: 2000,
            utilityDepositVilla: 4000,
          ),
        _ => const EmirateRentDefaults(
            registration: TenancyRegistration.municipalityAttestation,
            registrationFee: 0,
            municipalityFeePct: 0,
            utility: UtilityProvider.etihadWe,
            utilityDepositApartment: 1000,
            utilityDepositVilla: 2000,
          ),
      };

  /// Typical security deposit as % of annual rent.
  static double securityDepositPct(PropertyType t) => switch (t) {
        PropertyType.villa => 10,
        PropertyType.shared => 8.33, // roughly one month of rent
        _ => 5,
      };

  /// Typical agency commission as % of annual rent (VAT added separately).
  static double commissionPct(PropertyType t) =>
      t == PropertyType.shared ? 0 : 5;
}

/// Typical annual rent estimates (AED) used only to pre-fill the cost of
/// living and emirate comparison tools. Real rents vary widely by area.
class RentEstimates {
  RentEstimates._();

  static const Map<Emirate, Map<PropertyType, double>> annual = {
    Emirate.dubai: {
      PropertyType.shared: 30000,
      PropertyType.studio: 55000,
      PropertyType.oneBed: 80000,
      PropertyType.twoBed: 120000,
      PropertyType.threeBed: 170000,
      PropertyType.villa: 260000,
    },
    Emirate.abuDhabi: {
      PropertyType.shared: 26000,
      PropertyType.studio: 45000,
      PropertyType.oneBed: 65000,
      PropertyType.twoBed: 95000,
      PropertyType.threeBed: 135000,
      PropertyType.villa: 200000,
    },
    Emirate.sharjah: {
      PropertyType.shared: 18000,
      PropertyType.studio: 28000,
      PropertyType.oneBed: 38000,
      PropertyType.twoBed: 52000,
      PropertyType.threeBed: 68000,
      PropertyType.villa: 110000,
    },
    Emirate.ajman: {
      PropertyType.shared: 15000,
      PropertyType.studio: 22000,
      PropertyType.oneBed: 30000,
      PropertyType.twoBed: 40000,
      PropertyType.threeBed: 52000,
      PropertyType.villa: 85000,
    },
    Emirate.rasAlKhaimah: {
      PropertyType.shared: 15000,
      PropertyType.studio: 24000,
      PropertyType.oneBed: 33000,
      PropertyType.twoBed: 45000,
      PropertyType.threeBed: 60000,
      PropertyType.villa: 95000,
    },
    Emirate.fujairah: {
      PropertyType.shared: 14000,
      PropertyType.studio: 22000,
      PropertyType.oneBed: 30000,
      PropertyType.twoBed: 40000,
      PropertyType.threeBed: 52000,
      PropertyType.villa: 80000,
    },
    Emirate.ummAlQuwain: {
      PropertyType.shared: 13000,
      PropertyType.studio: 20000,
      PropertyType.oneBed: 27000,
      PropertyType.twoBed: 36000,
      PropertyType.threeBed: 48000,
      PropertyType.villa: 75000,
    },
  };

  static double of(Emirate e, PropertyType t) => annual[e]![t]!;
}

/// Relative price level of non-rent spending versus Dubai (1.0). These are
/// rough, editable assumptions, not statistics.
class EmiratePriceLevel {
  EmiratePriceLevel._();
  static double of(Emirate e) => switch (e) {
        Emirate.dubai => 1.0,
        Emirate.abuDhabi => 0.97,
        Emirate.sharjah => 0.88,
        Emirate.ajman => 0.85,
        Emirate.rasAlKhaimah => 0.86,
        Emirate.fujairah => 0.85,
        Emirate.ummAlQuwain => 0.84,
      };

  /// Only Dubai has Salik road tolls; Abu Dhabi has Darb tolls.
  static bool hasRoadTolls(Emirate e) =>
      e == Emirate.dubai || e == Emirate.abuDhabi;
}

/// Visa and residency cost line items. All amounts are editable ESTIMATES
/// per person; official fees vary by emirate, visa type, validity, urgency
/// and service channel.
enum VisaCostItem {
  entryPermit,
  statusChange,
  residenceVisa,
  emiratesIdPerYear,
  emiratesIdService,
  medicalExam,
  typingServiceFees,
  healthInsurance,
}

class VisaEstimates {
  VisaEstimates._();

  static const Map<VisaCostItem, double> perPerson = {
    VisaCostItem.entryPermit: 500,
    VisaCostItem.statusChange: 700,
    VisaCostItem.residenceVisa: 1100,
    VisaCostItem.emiratesIdPerYear: 100,
    VisaCostItem.emiratesIdService: 170,
    VisaCostItem.medicalExam: 350,
    VisaCostItem.typingServiceFees: 250,
    VisaCostItem.healthInsurance: 800,
  };
}
