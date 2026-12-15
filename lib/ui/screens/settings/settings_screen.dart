import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../config/app_config.dart';
import '../../../core/app_settings.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../services/ads_service.dart';
import '../../../services/links_service.dart';
import '../../widgets/tool_scaffold.dart';
import '../planner/reminders_screen.dart';
import 'legal_screens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.services.settings;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: s,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
              child: Text(l.navSettings, style: context.text.headlineMedium),
            ),
            _Group(title: l.appearance, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.palette_outlined, color: context.colors.primary),
                      const SizedBox(width: 16),
                      Text(l.theme, style: context.text.bodyLarge),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        key: const Key('themeSelector'),
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: const Icon(Icons.brightness_auto_outlined),
                            label: Text(l.themeSystem, maxLines: 2, textAlign: TextAlign.center),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: const Icon(Icons.light_mode_outlined),
                            label: Text(l.themeLight),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: const Icon(Icons.dark_mode_outlined),
                            label: Text(l.themeDark),
                          ),
                        ],
                        selected: {s.themeMode},
                        onSelectionChanged: (v) => s.setThemeMode(v.first),
                      ),
                    ),
                  ],
                ),
              ),
            ]),
            _Group(title: l.language, children: [
              RadioGroup<AppLanguage>(
                groupValue: s.language,
                onChanged: (v) {
                  if (v != null) _changeLanguage(context, v);
                },
                child: Column(children: [
                  RadioListTile<AppLanguage>(
                    value: AppLanguage.en,
                    title: const Text('English'),
                    secondary: const Icon(Icons.translate_rounded),
                  ),
                  RadioListTile<AppLanguage>(
                    value: AppLanguage.ar,
                    title: const Text('العربية'),
                    secondary: const Icon(Icons.translate_rounded),
                  ),
                ]),
              ),
            ]),
            _Group(title: l.application, children: [
              _Tile(
                icon: Icons.slideshow_outlined,
                title: l.replayTutorial,
                onTap: () => s.replayOnboarding(),
              ),
              _Tile(
                icon: Icons.notifications_active_outlined,
                title: l.toolReminders,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const RemindersScreen())),
              ),
              _Tile(
                icon: Icons.privacy_tip_outlined,
                title: l.privacyPolicy,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: AdsService.instance.privacyOptionsRequired,
                builder: (context, required, _) => required
                    ? _Tile(
                        icon: Icons.manage_accounts_outlined,
                        title: l.adPrivacyChoices,
                        onTap: () => AdsService.instance.showPrivacyOptions(),
                      )
                    : const SizedBox.shrink(),
              ),
              _Tile(
                icon: Icons.gavel_outlined,
                title: l.termsConditions,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const TermsScreen())),
              ),
              _Tile(
                icon: Icons.info_outline_rounded,
                title: l.aboutApp,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
              FutureBuilder(
                future: LinksService.packageInfo(),
                builder: (context, snap) => _Tile(
                  icon: Icons.tag_rounded,
                  title: l.appVersion,
                  trailing: Text(
                    snap.data == null ? '-' : '${snap.data!.version} (${snap.data!.buildNumber})',
                    style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ),
              ),
            ]),
            _Group(title: l.feedback, children: [
              _Tile(
                key: const Key('rateTile'),
                icon: Icons.star_rate_rounded,
                iconColor: AppColors.gold,
                title: l.rateApp,
                subtitle: l.rateAppSubtitle,
                onTap: () async {
                  final ok = await LinksService.openPlayStoreListing();
                  if (!ok && context.mounted) _snack(context, l.couldNotOpen);
                },
              ),
              _Tile(
                icon: Icons.share_outlined,
                title: l.shareApp,
                onTap: () async {
                  final pkg = await LinksService.packageName();
                  await LinksService.shareText(
                      '${l.shareAppMessage}\n${AppConfig.playStoreWebUrl(pkg)}');
                },
              ),
              _Tile(
                icon: Icons.mail_outline_rounded,
                title: l.contactDeveloper,
                onTap: () async {
                  if (AppConfig.supportEmail.isEmpty) {
                    _snack(context, l.contactNotConfigured);
                    return;
                  }
                  final ok = await LinksService.email(AppConfig.supportEmail, l.appName);
                  if (!ok && context.mounted) _snack(context, l.couldNotOpen);
                },
              ),
            ]),
            _Group(title: l.exitBehavior, children: [
              SwitchListTile(
                key: const Key('confirmExitSwitch'),
                secondary: Icon(Icons.exit_to_app_rounded, color: context.colors.primary),
                title: Text(l.confirmBeforeExit),
                subtitle: Text(l.confirmBeforeExitSubtitle),
                value: s.confirmExit,
                onChanged: s.setConfirmExit,
              ),
            ]),
            _Group(title: l.dataManagement, children: [
              _Tile(
                icon: Icons.bookmark_remove_outlined,
                title: l.clearSavedCalculations,
                onTap: () async {
                  final ok = await confirmDialog(context,
                      title: l.clearSavedCalculations, message: l.clearSavedMessage, confirm: l.clear);
                  if (!ok || !context.mounted) return;
                  await context.services.saved.clear();
                  if (context.mounted) _snack(context, l.done);
                },
              ),
              _Tile(
                icon: Icons.restart_alt_rounded,
                title: l.resetPlanner,
                onTap: () async {
                  final ok = await confirmDialog(context,
                      title: l.resetPlanner, message: l.resetPlannerMessage, confirm: l.reset);
                  if (!ok || !context.mounted) return;
                  final services = context.services;
                  await services.data.resetPlanner();
                  services.offers.refresh();
                  if (context.mounted) _snack(context, l.done);
                },
              ),
              _Tile(
                icon: Icons.delete_forever_outlined,
                iconColor: FinanceColors.of(context).negative,
                title: l.clearAllData,
                subtitle: l.clearAllDataSubtitle,
                onTap: () async {
                  final ok = await confirmDialog(context,
                      title: l.clearAllData, message: l.clearAllMessage, confirm: l.deleteEverything);
                  if (!ok || !context.mounted) return;
                  final services = context.services;
                  await services.reminders.clearAll();
                  await services.data.clearAll();
                  services.saved.refresh();
                  services.offers.refresh();
                  services.settings.reloadFromStore();
                },
              ),
            ]),
            const SizedBox(height: 8),
            Center(
              child: Text(
                l.notGovernmentApp,
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeLanguage(BuildContext context, AppLanguage v) async {
    final services = context.services;
    await services.settings.setLanguage(v);
    // Reschedule notifications so their text follows the new language.
    final l = lookupAppLocalizations(Locale(v.name));
    await services.reminders.rescheduleAll(reminderText(l));
  }

  static void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: context.text.labelMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? context.colors.primary),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right_rounded)),
      onTap: onTap,
    );
  }
}
