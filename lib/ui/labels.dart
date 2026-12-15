import '../data/reference_data.dart';
import '../data/repositories.dart';
import '../domain/common.dart';
import '../domain/cost_of_living.dart';
import '../domain/emirate_compare.dart';
import '../domain/first30.dart';
import '../domain/gratuity.dart';
import '../domain/planner.dart';
import '../domain/reminder.dart';
import '../domain/visa.dart';
import '../l10n/gen/app_localizations.dart';

/// Localized names for domain enums, kept out of the domain layer.
extension Labels on AppLocalizations {
  String emirateLabel(Emirate e) => switch (e) {
        Emirate.dubai => emirateDubai,
        Emirate.abuDhabi => emirateAbuDhabi,
        Emirate.sharjah => emirateSharjah,
        Emirate.ajman => emirateAjman,
        Emirate.rasAlKhaimah => emirateRak,
        Emirate.fujairah => emirateFujairah,
        Emirate.ummAlQuwain => emirateUaq,
      };

  String propertyLabel(PropertyType p) => switch (p) {
        PropertyType.studio => propStudio,
        PropertyType.oneBed => propOneBed,
        PropertyType.twoBed => propTwoBed,
        PropertyType.threeBed => propThreeBed,
        PropertyType.villa => propVilla,
        PropertyType.shared => propShared,
      };

  String utilityLabel(UtilityProvider u) => switch (u) {
        UtilityProvider.dewa => utilDewa,
        UtilityProvider.taqa => utilTaqa,
        UtilityProvider.sewa => utilSewa,
        UtilityProvider.etihadWe => utilEtihadWe,
      };

  String registrationLabel(TenancyRegistration r) => switch (r) {
        TenancyRegistration.ejari => regEjari,
        TenancyRegistration.tawtheeq => regTawtheeq,
        TenancyRegistration.municipalityAttestation => regMunicipality,
      };

  String jurisdictionLabel(Jurisdiction j) => switch (j) {
        Jurisdiction.federal => jurFederal,
        Jurisdiction.difc => jurDifc,
        Jurisdiction.adgm => jurAdgm,
      };

  String gratuityNoteLabel(GratuityNote n) => switch (n) {
        GratuityNote.notEligibleUnderOneYear => gnNotEligible,
        GratuityNote.capApplied => gnCapApplied,
        GratuityNote.partTimeProRata => gnPartTime,
        GratuityNote.basicWageOnly => gnBasicOnly,
        GratuityNote.altSchemeSplit => gnAltScheme,
        GratuityNote.altSchemeReturnsExcluded => gnReturnsExcluded,
        GratuityNote.difcDewsSplit => gnDifcDews,
        GratuityNote.difcPreDewsAtCurrentWage => gnDifcPreDews,
        GratuityNote.adgmNoCap => gnAdgmNoCap,
        GratuityNote.adgmSchemeInstead => gnAdgmScheme,
        GratuityNote.preLawResignationRules => gnPreLaw,
        GratuityNote.unpaidAbsenceExcluded => gnUnpaidAbsence,
      };

  String visaCategoryLabel(VisaCategory c) => switch (c) {
        VisaCategory.employment => visaEmployment,
        VisaCategory.family => visaFamily,
        VisaCategory.spouse => visaSpouse,
        VisaCategory.child => visaChild,
        VisaCategory.domesticWorker => visaDomestic,
        VisaCategory.residenceRenewal => visaResidenceRenewal,
        VisaCategory.emiratesIdRenewal => visaEidRenewal,
      };

  String visaItemLabel(VisaCostItem i) => switch (i) {
        VisaCostItem.entryPermit => viEntryPermit,
        VisaCostItem.statusChange => viStatusChange,
        VisaCostItem.residenceVisa => viResidence,
        VisaCostItem.emiratesIdPerYear => viEidPerYear,
        VisaCostItem.emiratesIdService => viEidService,
        VisaCostItem.medicalExam => viMedical,
        VisaCostItem.typingServiceFees => viTyping,
        VisaCostItem.healthInsurance => viInsurance,
      };

  String costGroupLabel(CostGroup g) => switch (g) {
        CostGroup.housing => groupHousing,
        CostGroup.food => groupFood,
        CostGroup.transport => groupTransport,
        CostGroup.family => groupFamily,
        CostGroup.personal => groupPersonal,
      };

  String costItemLabel(CostItem i) => switch (i) {
        CostItem.rent => ciRent,
        CostItem.electricity => ciElectricity,
        CostItem.water => ciWater,
        CostItem.cooling => ciCooling,
        CostItem.internet => ciInternet,
        CostItem.groceries => ciGroceries,
        CostItem.restaurants => ciRestaurants,
        CostItem.coffee => ciCoffee,
        CostItem.publicTransport => ciPublicTransport,
        CostItem.fuel => ciFuel,
        CostItem.carMaintenance => ciCarMaintenance,
        CostItem.parking => ciParking,
        CostItem.salik => ciSalik,
        CostItem.taxi => ciTaxi,
        CostItem.schoolFees => ciSchoolFees,
        CostItem.childcare => ciChildcare,
        CostItem.childActivities => ciChildActivities,
        CostItem.mobile => ciMobile,
        CostItem.clothing => ciClothing,
        CostItem.entertainment => ciEntertainment,
        CostItem.gym => ciGym,
        CostItem.healthcare => ciHealthcare,
        CostItem.insurance => ciInsurance,
        CostItem.other => ciOther,
      };

  String standardLabel(LivingStandard s) => switch (s) {
        LivingStandard.budget => stdBudget,
        LivingStandard.comfortable => stdComfortable,
        LivingStandard.premium => stdPremium,
      };

  String householdLabel(HouseholdType h) => switch (h) {
        HouseholdType.single => hhSingle,
        HouseholdType.couple => hhCouple,
        HouseholdType.coupleOneChild => hhCoupleOne,
        HouseholdType.coupleTwoChildren => hhCoupleTwo,
        HouseholdType.custom => hhCustom,
      };

  String accommodationLabel(Accommodation a) => switch (a) {
        Accommodation.sharedRoom => accShared,
        Accommodation.studio => propStudio,
        Accommodation.oneBed => accOneBed,
        Accommodation.twoBed => accTwoBed,
        Accommodation.threeBed => accThreeBed,
        Accommodation.villa => propVilla,
        Accommodation.withFamily => accWithFamily,
      };

  String budgetCategoryLabel(BudgetCategory c) => switch (c) {
        BudgetCategory.housing => groupHousing,
        BudgetCategory.food => groupFood,
        BudgetCategory.transport => groupTransport,
        BudgetCategory.utilities => bcUtilities,
        BudgetCategory.family => groupFamily,
        BudgetCategory.personal => groupPersonal,
        BudgetCategory.other => ciOther,
      };

  String first30Label(First30Item i) => switch (i) {
        First30Item.temporaryAccommodation => f30TempAccommodation,
        First30Item.initialRent => f30InitialRent,
        First30Item.securityDeposit => f30SecurityDeposit,
        First30Item.agencyCommission => f30Commission,
        First30Item.transportation => f30Transport,
        First30Item.food => f30Food,
        First30Item.simCard => f30Sim,
        First30Item.internet => ciInternet,
        First30Item.utilityDeposits => f30UtilityDeposits,
        First30Item.householdEssentials => f30Household,
        First30Item.visaExpenses => f30Visa,
        First30Item.emergencyMoney => f30Emergency,
      };

  String compareCategoryLabel(CompareCategory c) => switch (c) {
        CompareCategory.rent => ciRent,
        CompareCategory.utilities => bcUtilities,
        CompareCategory.transportation => groupTransport,
        CompareCategory.groceries => ciGroceries,
        CompareCategory.entertainment => ciEntertainment,
        CompareCategory.school => ciSchoolFees,
      };

  String reminderTypeLabel(ReminderType t) => switch (t) {
        ReminderType.visaExpiry => remVisa,
        ReminderType.emiratesIdExpiry => remEid,
        ReminderType.tenancyExpiry => remTenancy,
        ReminderType.insuranceRenewal => remInsurance,
        ReminderType.other => remOther,
      };

  String toolLabel(ToolKind t) => switch (t) {
        ToolKind.gratuity => toolGratuity,
        ToolKind.salary => toolSalary,
        ToolKind.rent => toolRent,
        ToolKind.visa => toolVisa,
        ToolKind.costOfLiving => toolCostOfLiving,
        ToolKind.budget => toolBudget,
        ToolKind.emergencyFund => toolEmergency,
        ToolKind.savingsGoal => toolSavings,
        ToolKind.remittance => toolRemittance,
        ToolKind.first30 => toolFirst30,
        ToolKind.emirateCompare => toolCompare,
        ToolKind.jobOffers => toolOffers,
      };
}
