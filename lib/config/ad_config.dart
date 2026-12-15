/// AdMob configuration: the ONLY place ad unit IDs live.
///
/// - Development builds always use Google's official test IDs.
/// - To ship real ads, paste your ad unit IDs into [_production*] below and
///   build with `--dart-define=PRODUCTION_ADS=true` (the GitHub Actions
///   workflow does this when you tick "Use production ad IDs").
/// - The AdMob APPLICATION ID (ca-app-pub-...~...) is configured separately in
///   android/app/build.gradle.kts via the ADMOB_APP_ID secret/variable,
///   because Android reads it from the manifest before Dart starts.
class AdConfig {
  AdConfig._();

  /// Set at build time. Defaults to false (test ads).
  static const bool useProductionAds = bool.fromEnvironment('PRODUCTION_ADS');

  // ---- Your production ad unit IDs (replace before publishing) ----------
  static const String _productionBanner = 'ca-app-pub-XXXXXXXXXXXXXXXX/BBBBBBBBBB';
  static const String _productionInterstitial = 'ca-app-pub-XXXXXXXXXXXXXXXX/IIIIIIIIII';
  static const String _productionAppOpen = 'ca-app-pub-XXXXXXXXXXXXXXXX/OOOOOOOOOO';
  static const String _productionRewarded = 'ca-app-pub-XXXXXXXXXXXXXXXX/RRRRRRRRRR';

  // ---- Google's official Android test IDs (safe for development) ---------
  static const String _testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const String _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static bool get _prodConfigured =>
      useProductionAds && !_productionBanner.contains('XXXX');

  static String get bannerId => _prodConfigured ? _productionBanner : _testBanner;
  static String get interstitialId =>
      _prodConfigured ? _productionInterstitial : _testInterstitial;
  static String get appOpenId => _prodConfigured ? _productionAppOpen : _testAppOpen;
  static String get rewardedId => _prodConfigured ? _productionRewarded : _testRewarded;

  // ---- Frequency rules ----------------------------------------------------

  /// Minimum time between two interstitials.
  static const Duration interstitialCooldown = Duration(minutes: 3);

  /// Show an interstitial on at most every Nth eligible tool exit.
  static const int interstitialEveryNthExit = 3;

  /// No interstitial during the first part of a session.
  static const Duration interstitialSessionGrace = Duration(seconds: 90);

  /// Minimum time between two app-open ads.
  static const Duration appOpenCooldown = Duration(hours: 4);

  /// The app must have been in the background at least this long.
  static const Duration appOpenMinBackground = Duration(seconds: 30);

  /// Google recommends discarding app-open ads older than 4 hours.
  static const Duration appOpenMaxAge = Duration(hours: 4);
}
