import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';

/// Central AdMob controller: consent, SDK initialization, preloading and
/// frequency capping for interstitial, app-open and rewarded ads.
///
/// Every method is safe to call offline or before initialization: ads simply
/// do not show and the app keeps working.
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  /// Disabled in widget tests and whenever initialization fails.
  bool enabled = true;

  final ValueNotifier<bool> canRequestAds = ValueNotifier(false);
  final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier(false);

  bool _initStarted = false;
  final DateTime _sessionStart = DateTime.now();

  InterstitialAd? _interstitial;
  bool _interstitialLoading = false;
  DateTime? _lastInterstitial;
  int _eligibleExits = 0;

  AppOpenAd? _appOpen;
  bool _appOpenLoading = false;
  DateTime? _appOpenLoadedAt;
  DateTime? _lastAppOpen;
  DateTime? _backgroundedAt;
  bool _suppressAppOpen = false;
  StreamSubscription<AppState>? _appStateSub;

  RewardedAd? _rewarded;
  bool _rewardedLoading = false;

  bool _fullScreenShowing = false;

  /// Gathers consent (UMP) and starts the SDK. Call once, after onboarding.
  Future<void> initialize() async {
    if (!enabled || _initStarted) return;
    _initStarted = true;
    try {
      final completer = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          await ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) {
            if (e != null) debugPrint('Consent form: ${e.message}');
          });
          if (!completer.isCompleted) completer.complete();
        },
        (FormError e) {
          debugPrint('Consent info update failed: ${e.message}');
          if (!completer.isCompleted) completer.complete();
        },
      );
      await completer.future.timeout(const Duration(seconds: 20), onTimeout: () {});
      await _refreshPrivacyStatus();
      // Consent obtained in a previous session also allows requests now.
      if (await ConsentInformation.instance.canRequestAds()) {
        await _startSdk();
      }
    } catch (e) {
      debugPrint('Ads initialization skipped: $e');
    }
  }

  Future<void> _refreshPrivacyStatus() async {
    try {
      privacyOptionsRequired.value =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
              PrivacyOptionsRequirementStatus.required;
    } catch (_) {}
  }

  Future<void> _startSdk() async {
    if (canRequestAds.value) return;
    await MobileAds.instance.initialize();
    canRequestAds.value = true;
    _loadInterstitial();
    _loadAppOpen();
    _loadRewarded();
    await AppStateEventNotifier.startListening();
    _appStateSub = AppStateEventNotifier.appStateStream.listen(_onAppState);
  }

  /// Opens the consent / privacy options form (Settings tile).
  Future<void> showPrivacyOptions() async {
    if (!enabled) return;
    _suppressAppOpen = true;
    await ConsentForm.showPrivacyOptionsForm((FormError? e) {
      if (e != null) debugPrint('Privacy options: ${e.message}');
    });
    await _refreshPrivacyStatus();
    if (await ConsentInformation.instance.canRequestAds()) await _startSdk();
  }

  // ---------------------------------------------------------------- Interstitial

  void _loadInterstitial() {
    if (!canRequestAds.value || _interstitial != null || _interstitialLoading) return;
    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (err) {
          _interstitialLoading = false;
          debugPrint('Interstitial failed: ${err.message}');
        },
      ),
    );
  }

  /// Call when the user leaves a tool screen. [used] is true when the user
  /// actually produced a result. Ads are never shown after every
  /// calculation: a cooldown, a session grace period and an every-Nth-exit
  /// rule apply.
  void onToolExit({required bool used}) {
    if (!used || !canRequestAds.value || _fullScreenShowing) return;
    _eligibleExits++;
    final now = DateTime.now();
    if (now.difference(_sessionStart) < AdConfig.interstitialSessionGrace) return;
    if (_lastInterstitial != null &&
        now.difference(_lastInterstitial!) < AdConfig.interstitialCooldown) {
      return;
    }
    if (_eligibleExits % AdConfig.interstitialEveryNthExit != 0) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
      onAdDismissedFullScreenContent: (a) {
        _fullScreenShowing = false;
        a.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        _fullScreenShowing = false;
        a.dispose();
        _loadInterstitial();
      },
    );
    _lastInterstitial = now;
    ad.show();
  }

  // -------------------------------------------------------------------- App open

  void _loadAppOpen() {
    if (!canRequestAds.value || _appOpenLoading) return;
    if (_appOpen != null && !_appOpenExpired) return;
    _appOpen?.dispose();
    _appOpen = null;
    _appOpenLoading = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenLoading = false;
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (err) {
          _appOpenLoading = false;
          debugPrint('App open failed: ${err.message}');
        },
      ),
    );
  }

  bool get _appOpenExpired =>
      _appOpenLoadedAt == null ||
      DateTime.now().difference(_appOpenLoadedAt!) > AdConfig.appOpenMaxAge;

  /// Prevents the next foreground event from showing an app-open ad. Used
  /// before opening share sheets, the browser, the store or e-mail.
  void suppressNextAppOpen() => _suppressAppOpen = true;

  void _onAppState(AppState state) {
    final now = DateTime.now();
    if (state == AppState.background) {
      _backgroundedAt = now;
      return;
    }
    // Foreground.
    final wasAway = _backgroundedAt == null
        ? Duration.zero
        : now.difference(_backgroundedAt!);
    _backgroundedAt = null;
    if (_suppressAppOpen) {
      _suppressAppOpen = false;
      return;
    }
    if (_fullScreenShowing) return;
    if (wasAway < AdConfig.appOpenMinBackground) return;
    if (_lastAppOpen != null &&
        now.difference(_lastAppOpen!) < AdConfig.appOpenCooldown) {
      return;
    }
    final ad = _appOpen;
    if (ad == null || _appOpenExpired) {
      _loadAppOpen();
      return;
    }
    _appOpen = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
      onAdDismissedFullScreenContent: (a) {
        _fullScreenShowing = false;
        a.dispose();
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        _fullScreenShowing = false;
        a.dispose();
        _loadAppOpen();
      },
    );
    _lastAppOpen = now;
    ad.show();
  }

  // -------------------------------------------------------------------- Rewarded

  void _loadRewarded() {
    if (!canRequestAds.value || _rewarded != null || _rewardedLoading) return;
    _rewardedLoading = true;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedLoading = false;
          _rewarded = ad;
        },
        onAdFailedToLoad: (err) {
          _rewardedLoading = false;
          debugPrint('Rewarded failed: ${err.message}');
        },
      ),
    );
  }

  /// Whether a rewarded ad is ready right now.
  bool get rewardedReady => _rewarded != null;

  /// Shows a rewarded ad. Completes with true if the reward was earned.
  /// If no ad is available (offline, no fill, no consent) it completes with
  /// null so the caller can grant the feature anyway: essential features are
  /// never blocked behind ads.
  Future<bool?> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return null;
    }
    _rewarded = null;
    final completer = Completer<bool?>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
      onAdDismissedFullScreenContent: (a) {
        _fullScreenShowing = false;
        a.dispose();
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        _fullScreenShowing = false;
        a.dispose();
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(null);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return completer.future;
  }

  Future<void> dispose() async {
    await _appStateSub?.cancel();
  }
}
