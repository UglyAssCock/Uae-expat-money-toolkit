# UAE Expat Money Toolkit

*Your financial companion for living and working in the UAE.*

An offline-first Android app (Flutter, Material 3) in English and Arabic (full RTL). It covers:
- end-of-service gratuity
- salary and job-offer comparison
- rent and moving costs
- visa and Emirates ID estimates
- cost of living
- a financial planner
- a "first 30 days" checklist
- comparing emirates
- local expiry reminders

There is no account, no server and no subscription. Everything is stored on the phone.

> **Disclaimer (shown in the app):** This application provides estimates for informational purposes only. Fees, laws, contract terms, government charges, and calculation methods may change or vary depending on the individual case. Users should verify information with official authorities, their employer, a qualified professional, or the relevant government entity before making financial decisions.

---

## 1. Build the app using only your phone

You do not need a computer. GitHub Actions builds the app for you.

1. Open this repository in your phone browser (desktop mode helps).
2. Every push runs the **Build Android app** workflow automatically. You can also start it by hand from **Actions > Build Android app > Run workflow**.
3. Wait for the green tick (about 10-15 minutes). Open the run, scroll to **Artifacts** and download:
   - `app-release-apk-N`: the APK. Unzip it and install it on your phone. You may need to allow "Install unknown apps" for your browser or file manager.
   - `app-release-aab-N`: the App Bundle to upload to Google Play.
4. If the artifact name ends in `-debug-signed`, no upload key is configured yet. That APK is fine for testing on your phone, but Google Play will reject it. See section 2.

If a run fails, open the red step. The workflow prints a clear error for missing secrets. For code problems, the **Analyze code** or **Run tests** step shows the file and line.

## 2. Signing (required for Google Play)

Google Play needs every release signed with the same **upload key**. Keys are **never stored in the repository**. They live only in GitHub Secrets.

### Create the key without a computer (once)

1. Go to **Settings > Secrets and variables > Actions > New repository secret** and create:
   - `KEY_ALIAS`: for example `upload`.
   - `KEYSTORE_PASSWORD`: a strong password of at least 6 characters.
   - `KEY_PASSWORD`: **the same value** as `KEYSTORE_PASSWORD`.
2. Go to **Actions > Create upload keystore (run once) > Run workflow** and type `CREATE`.
3. Download the artifact `upload-keystore-DOWNLOAD-AND-KEEP-PRIVATE`. It contains:
   - `upload-keystore.jks`: keep it somewhere safe and private, such as Google Drive plus a second copy. If you lose it you must ask Google Play support to reset your upload key.
   - `KEYSTORE_BASE64.txt`: open it, copy all of the text, and create the secret `KEYSTORE_BASE64` with it.
4. Delete that workflow run (**...** > **Delete workflow run**). The artifact also expires after one day anyway.
5. Do not run the keystore workflow again once the app is on Google Play.

From now on every build is signed with your upload key. Enable **Play App Signing** in the Play Console when you create the app; this is the default.

> Use a **private** repository if possible. Even in a public repository, secrets are never shown in logs, and the keystore artifact is password-protected and short-lived.

## 3. Before publishing: things only you can fill in

| What | Where |
|---|---|
| Support e-mail for "Contact developer" | `lib/config/app_config.dart` > `supportEmail` |
| Public privacy policy URL (Play Console requires one) | `lib/config/app_config.dart` > `privacyPolicyUrl`. The full policy text is also in the app under Settings > Privacy Policy, and you can host the same text on GitHub Pages or Google Sites. |
| AdMob **ad unit** IDs | `lib/config/ad_config.dart` (replace the `ca-app-pub-XXXX...` placeholders) |
| AdMob **App ID** (`ca-app-pub-...~...`) | Repository secret `ADMOB_APP_ID` |
| App version | `version:` in `pubspec.yaml`. The build number is set automatically from the workflow run number. |

### Ads

- By default every build uses **Google's official test ads**. That is safe: you can tap them without risking your AdMob account.
- For a release with real ads:
  1. Paste your four ad unit IDs into `ad_config.dart`.
  2. Add the `ADMOB_APP_ID` secret.
  3. Run **Build Android app** by hand with **Use production AdMob IDs** ticked.
- If the IDs are still placeholders, the app keeps using test ads.
- Formats and limits:
  - A banner at the bottom of tool screens.
  - An interstitial after at most every 3rd tool exit: at least 3 minutes apart, and never in the first 90 seconds.
  - An app-open ad when you return after at least 30 seconds away, at most once every 4 hours.
  - An optional rewarded ad that unlocks the "Export detailed report" extra. Core calculations are never locked, and if no ad loads, the extra is granted anyway.
- Consent uses Google's UMP SDK. Configure the GDPR/US-state messages in AdMob > Privacy & messaging. "Privacy options" then appears in Settings when required.

### Rate the App

The **Rate the App** tile:
- tries `market://details?id=<package>` first (the Play Store app);
- then falls back to `https://play.google.com/store/apps/details?id=<package>`.

The package name comes from Android at runtime (`com.uae.expatmoneytoolkit`). The link only works once the app is **published** on Google Play. Before that, the Play Store shows "item not found". No URL is invented.

## 4. Keeping figures accurate

All legal rules and fee estimates are kept apart from the UI. Each one has a source and a "last reviewed" date.

- `lib/data/legal_rules.dart`: gratuity rules:
  - **UAE federal:** Federal Decree-Law 33/2021. 21 days' basic pay per year for the first 5 years, 30 days per year after that, at least 1 year of service, capped at 2 years' basic pay.
  - **Alternative end-of-service savings scheme:** Cabinet Resolution 96/2023.
  - **DIFC:** DEWS since 1 Feb 2020, 5.83% / 8.33%.
  - **ADGM:** Employment Regulations 2024, with no two-year cap.
- `lib/data/reference_data.dart`: rent, utility, registration, visa and cost-of-living **defaults**. These are **editable estimates, not official prices**. The app labels them "Estimate" and asks users to verify them.

When you check a figure against an official source, update it and the `lastReviewed` date, then commit. Official sources are listed in the app under Settings > About and in `reference_data.dart`.

## 5. Editing text and translations

All texts are in `lib/l10n/app_en.arb` (English) and `lib/l10n/app_ar.arb` (Arabic). You can edit them directly in the GitHub web editor:
1. Keep each key the same in both files.
2. Keep `{placeholders}` unchanged.

`tool/l10n_source.py` regenerates both files from one list. It is a convenience for bulk edits; you do not need to run it.

The Dart code for translations (`lib/l10n/gen/`) is generated during the build and is not committed.

## 6. Project structure

```
lib/
  config/       app + AdMob configuration
  core/         settings, storage, theme, number/date formatting
  domain/       pure calculation engine (no UI): gratuity, salary, rent, visa,
                cost of living, planner, first 30 days, emirate comparison, reminders
  data/         legal rules, reference estimates, local repositories
  services/     ads, local notifications, links (Play Store, share, e-mail)
  ui/           widgets and screens (home, tools, planner, settings, onboarding)
test/           calculation, settings, localization and widget tests
tool/           icon and translation generators (optional, need Python)
store/          512x512 Play Store icon
.github/workflows/  build + one-time keystore creation
```

## 7. Privacy

- The app has no backend and does not collect personal data.
- Calculations, saved results, planner data and reminders stay in local storage on the device.
- Reminders are local notifications scheduled on the phone.
- The only network use is Google Mobile Ads, which runs under the consent choices described in the in-app privacy policy.

## 8. Known limitations

- Fee and cost figures are estimates that change over time. They must be reviewed periodically.
- Reminders use inexact scheduling, so Android may deliver them a few minutes late. Some phone makers' battery savers can delay them further.
- Exchange rates for remittances are entered by hand. The app does not fetch live rates.
- The app supports Android only.
