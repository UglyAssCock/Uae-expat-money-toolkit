/// Central, non-secret application configuration.
///
/// Edit these values before publishing. Nothing here is a password or key.
class AppConfig {
  AppConfig._();

  static const String appName = 'UAE Expat Money Toolkit';

  /// Android application ID. Must match `applicationId` in
  /// android/app/build.gradle.kts. The Rate the App tile builds the Google
  /// Play link from the package name reported by Android at runtime and only
  /// falls back to this value if that lookup fails.
  static const String packageName = 'com.uae.expatmoneytoolkit';

  /// Support e-mail address used by the "Contact developer" tile.
  /// Leave empty to make the tile explain that no contact address is set.
  static const String supportEmail = '';

  /// Optional public URL of your hosted privacy policy (Google Play requires
  /// one in the Play Console). The full policy is also shown inside the app.
  static const String privacyPolicyUrl = '';

  static String playStoreMarketUri(String package) =>
      'market://details?id=$package';

  static String playStoreWebUrl(String package) =>
      'https://play.google.com/store/apps/details?id=$package';
}
