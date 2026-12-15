import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../config/app_config.dart';
import '../../../data/legal_rules.dart';
import '../../../data/reference_data.dart';
import '../../../services/links_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/cards.dart';

class _DocScreen extends StatelessWidget {
  const _DocScreen({required this.title, required this.sections, this.header, this.footer});
  final String title;
  final List<(String, String)> sections;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ?header,
          for (final (h, b) in sections)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                title: h,
                child: Text(b, style: context.text.bodyMedium?.copyWith(height: 1.55)),
              ),
            ),
          ?footer,
        ],
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _DocScreen(
      title: l.privacyPolicy,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: NoteCard(text: l.privacyEffective(ReferenceData.lastReviewed)),
      ),
      sections: [
        (l.privacyS1Title, l.privacyS1),
        (l.privacyS2Title, l.privacyS2),
        (l.privacyS3Title, l.privacyS3),
        (l.privacyS4Title, l.privacyS4),
        (l.privacyS5Title, l.privacyS5),
        (l.privacyS6Title, l.privacyS6),
        (l.privacyS7Title, l.privacyS7),
      ],
      footer: AppConfig.privacyPolicyUrl.isEmpty
          ? null
          : TextButton.icon(
              onPressed: () => LinksService.openUrl(AppConfig.privacyPolicyUrl),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l.openOnlineVersion),
            ),
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _DocScreen(
      title: l.termsConditions,
      sections: [
        (l.termsS1Title, l.termsS1),
        (l.termsS2Title, l.termsS2),
        (l.termsS3Title, l.termsS3),
        (l.termsS4Title, l.termsS4),
        (l.termsS5Title, l.termsS5),
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rules = [
      FederalGratuityRules.source,
      AlternativeSchemeRules.source,
      DifcRules.source,
      AdgmRules.source,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.aboutApp)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SizedBox(height: 12),
          const Center(child: AppLogo(size: 84)),
          const SizedBox(height: 14),
          Text(l.appName, textAlign: TextAlign.center, style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(l.tagline,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
          const SizedBox(height: 20),
          SectionCard(title: l.aboutTitle, child: Text(l.aboutBody, style: context.text.bodyMedium?.copyWith(height: 1.55))),
          const SizedBox(height: 12),
          const DisclaimerCard(),
          const SizedBox(height: 12),
          SectionCard(
            title: l.legalSources,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final r in rules)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('${r.name}\n${r.url}\n${l.lastReviewed(r.lastReviewed)}',
                        style: context.text.bodySmall),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l.officialSourcesTitle,
            subtitle: l.feesEstimateNote(ReferenceData.lastReviewed),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (name, url) in ReferenceData.officialSources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('$name\n$url', style: context.text.bodySmall),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l.appName,
              applicationIcon: const Padding(padding: EdgeInsets.all(8), child: AppLogo(size: 56)),
            ),
            child: Text(l.openSourceLicenses),
          ),
        ],
      ),
    );
  }
}
