import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import 'ads_service.dart';

/// Opening the store, browser, e-mail and the share sheet.
class LinksService {
  LinksService._();

  static PackageInfo? _info;

  static Future<PackageInfo?> packageInfo() async {
    try {
      return _info ??= await PackageInfo.fromPlatform();
    } catch (_) {
      return null;
    }
  }

  static Future<String> packageName() async =>
      (await packageInfo())?.packageName ?? AppConfig.packageName;

  /// Opens this app's Google Play listing: the Play Store app first, then the
  /// browser as a fallback. Returns false if neither could be opened.
  static Future<bool> openPlayStoreListing() async {
    final pkg = await packageName();
    AdsService.instance.suppressNextAppOpen();
    try {
      final market = Uri.parse(AppConfig.playStoreMarketUri(pkg));
      if (await launchUrl(market, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (e) {
      debugPrint('Play Store app unavailable: $e');
    }
    return openUrl(AppConfig.playStoreWebUrl(pkg));
  }

  static Future<bool> openUrl(String url) async {
    AdsService.instance.suppressNextAppOpen();
    try {
      return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> email(String to, String subject) async {
    AdsService.instance.suppressNextAppOpen();
    try {
      final uri = Uri(
        scheme: 'mailto',
        path: to,
        query: 'subject=${Uri.encodeComponent(subject)}',
      );
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<void> shareText(String text, {String? subject}) async {
    if (text.isEmpty) return;
    AdsService.instance.suppressNextAppOpen();
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: subject));
    } catch (e) {
      debugPrint('Share failed: $e');
    }
  }
}
