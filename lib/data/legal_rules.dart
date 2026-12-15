/// Legal rule parameters used by the end-of-service engine.
///
/// These are kept separate from the formulas so they can be updated without
/// touching calculation code. Each block records its source and the date the
/// parameters were last reviewed. Always re-check the official texts before
/// publishing an update.
library;

class RuleSource {
  const RuleSource(this.name, this.url, this.lastReviewed);
  final String name;
  final String url;

  /// ISO date (yyyy-mm-dd) of the last review of these parameters.
  final String lastReviewed;
}

/// UAE mainland private sector: Federal Decree-Law No. 33 of 2021
/// (in force 2 February 2022), Article 51.
class FederalGratuityRules {
  FederalGratuityRules._();
  static const int daysPerYearFirstPeriod = 21;
  static const int daysPerYearAfter = 30;
  static const int firstPeriodYears = 5;
  static const double minimumServiceYears = 1;

  /// Total gratuity may not exceed two years' (24 months') basic wage.
  static const int capMonthsOfBasic = 24;
  static final DateTime lawEffectiveDate = DateTime.utc(2022, 2, 2);

  static const source = RuleSource(
    'Federal Decree-Law No. 33 of 2021 on the Regulation of Labour Relations, Art. 51',
    'https://www.mohre.gov.ae',
    '2026-12-15',
  );
}

/// Federal alternative end-of-service savings scheme
/// (Cabinet Resolution No. 96 of 2023). Monthly employer contributions as a
/// percentage of basic wage.
class AlternativeSchemeRules {
  AlternativeSchemeRules._();
  static const double ratePctUnderFiveYears = 5.83;
  static const double ratePctFiveYearsPlus = 8.33;

  static const source = RuleSource(
    'Cabinet Resolution No. 96 of 2023 (Alternative End of Service Benefits Savings Scheme)',
    'https://www.mohre.gov.ae',
    '2026-12-15',
  );
}

/// DIFC: Employment Law No. 2 of 2019, as amended. From February 2020
/// employers fund DEWS (or another qualifying scheme) monthly instead of
/// accruing gratuity. Gratuity accrued before that date remains payable.
class DifcRules {
  DifcRules._();
  static final DateTime dewsStart = DateTime.utc(2020, 2, 1);
  static const double ratePctUnderFiveYears = 5.83;
  static const double ratePctFiveYearsPlus = 8.33;
  static const int daysPerYearFirstPeriod = 21;
  static const int daysPerYearAfter = 30;
  static const int firstPeriodYears = 5;

  static const source = RuleSource(
    'DIFC Employment Law No. 2 of 2019 (as amended) - DEWS / qualifying schemes',
    'https://www.difc.ae',
    '2026-12-15',
  );
}

/// ADGM: Employment Regulations 2024 (replacing the 2019 Regulations from
/// 2025). 21 / 30 days of basic wage per year, pro-rata, after one year of
/// service; the previous two-year cap was removed. Employers may offer a
/// pension or savings scheme instead of gratuity.
class AdgmRules {
  AdgmRules._();
  static const int daysPerYearFirstPeriod = 21;
  static const int daysPerYearAfter = 30;
  static const int firstPeriodYears = 5;
  static const double minimumServiceYears = 1;

  static const source = RuleSource(
    'ADGM Employment Regulations 2024',
    'https://www.adgm.com',
    '2026-12-15',
  );
}
