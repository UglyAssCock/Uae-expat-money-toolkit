import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../labels.dart';
import '../../tool_registry.dart';
import '../../widgets/app_logo.dart';

void openTool(BuildContext context, ToolInfo t, {void Function(int)? onOpenTab}) {
  if (t.builder == null) {
    onOpenTab?.call(2);
    return;
  }
  Navigator.of(context).push(MaterialPageRoute(builder: t.builder!));
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onOpenTab});
  final void Function(int) onOpenTab;

  static const _mainTools = [
    ToolId.gratuity,
    ToolId.salary,
    ToolId.rent,
    ToolId.visa,
    ToolId.costOfLiving,
    ToolId.planner,
  ];

  static const _shortcuts = [
    ToolId.first30,
    ToolId.compare,
    ToolId.savings,
    ToolId.remittance,
  ];

  String _greeting(BuildContext context) {
    final h = DateTime.now().hour;
    final l = context.l10n;
    if (h < 12) return l.goodMorning;
    if (h < 18) return l.goodAfternoon;
    return l.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  const AppLogo(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(context),
                            style: context.text.bodySmall
                                ?.copyWith(color: context.colors.onSurfaceVariant)),
                        Text(l.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: l.navSettings,
                    onPressed: () => onOpenTab(3),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 18)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _DashboardCard(onOpenTab: onOpenTab)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  for (var i = 0; i < _shortcuts.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _QuickAction(info: toolInfo(l, _shortcuts[i]))),
                  ],
                ],
              ),
            ),
          ),
          _header(context, l.financialTools),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 150,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _ToolCard(
                  info: toolInfo(l, _mainTools[i]),
                  onOpenTab: onOpenTab,
                  accent: i == 0,
                ),
                childCount: _mainTools.length,
              ),
            ),
          ),
          _header(context, l.featuredCalculator),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _FeaturedCard(info: toolInfo(l, ToolId.costOfLiving))),
          ),
          _header(context, l.financialTips),
          SliverToBoxAdapter(child: _TipsCarousel(tips: [
            (Icons.savings_outlined, l.tip1Title, l.tip1),
            (Icons.receipt_long_outlined, l.tip2Title, l.tip2),
            (Icons.workspace_premium_outlined, l.tip3Title, l.tip3),
            (Icons.currency_exchange_rounded, l.tip4Title, l.tip4),
            (Icons.event_available_outlined, l.tip5Title, l.tip5),
          ])),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String title) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        sliver: SliverToBoxAdapter(child: Text(title, style: context.text.titleLarge)),
      );
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.onOpenTab});
  final void Function(int) onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fc = FinanceColors.of(context);
    final services = context.services;
    return ListenableBuilder(
      listenable: Listenable.merge([services.reminders, services.saved]),
      builder: (context, _) {
        final reminders = services.reminders.all;
        final today = DateTime.now();
        final upcoming = reminders.where((r) => r.daysLeft(today) >= 0).firstOrNull;
        final savedCount = services.saved.all.length;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: fc.heroBg,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                end: -50,
                bottom: -70,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.16), width: 26),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(l.offlinePrivate,
                        style: context.text.labelSmall?.copyWith(
                            color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.dashboardTitle,
                    style: context.text.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    upcoming == null
                        ? l.dashboardSubtitle
                        : l.upcomingReminder(
                            upcoming.title.isEmpty ? l.reminderTypeLabel(upcoming.type) : upcoming.title,
                            upcoming.daysLeft(today),
                          ),
                    style: context.text.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.lime,
                            foregroundColor: AppColors.emeraldDeep,
                            minimumSize: const Size(64, 48),
                          ),
                          onPressed: () => openTool(context, toolInfo(l, ToolId.salary)),
                          child: Text(l.startWithSalary, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white38),
                            minimumSize: const Size(64, 48),
                          ),
                          onPressed: () => openTool(context, toolInfo(l, ToolId.reminders)),
                          child: Text(
                            reminders.isEmpty ? l.addReminderShort : l.remindersCount(reminders.length),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (savedCount > 0) ...[
                    const SizedBox(height: 10),
                    Text(l.savedCount(savedCount),
                        style: context.text.labelSmall?.copyWith(color: Colors.white60)),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.info});
  final ToolInfo info;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openTool(context, info),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(info.icon, size: 22, color: context.colors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                info.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.info, required this.onOpenTab, this.accent = false});
  final ToolInfo info;
  final void Function(int) onOpenTab;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final bg = accent ? AppColors.lime : context.colors.surface;
    final fg = accent ? AppColors.emeraldDeep : context.colors.onSurface;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => openTool(context, info, onOpenTab: onOpenTab),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: accent ? null : Border.all(color: context.colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent ? Colors.white.withValues(alpha: 0.55) : context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(info.icon, color: accent ? AppColors.emeraldDeep : context.colors.primary, size: 22),
                  ),
                  const Spacer(),
                  Icon(Icons.north_east_rounded, size: 18, color: fg.withValues(alpha: 0.5)),
                ],
              ),
              const Spacer(),
              Text(info.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 2),
              Text(info.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(color: fg.withValues(alpha: 0.65))),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.info});
  final ToolInfo info;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openTool(context, info),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: context.colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(l.featured,
                          style: context.text.labelSmall?.copyWith(
                              color: context.colors.onSecondaryContainer, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 10),
                    Text(info.title, style: context.text.titleMedium),
                    const SizedBox(height: 4),
                    Text(l.featuredDesc,
                        style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                    const SizedBox(height: 12),
                    Text(l.openCalculator,
                        style: context.text.labelLarge?.copyWith(color: context.colors.primary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _MiniBars(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small decorative dot-matrix bar chart.
class _MiniBars extends StatelessWidget {
  const _MiniBars();

  @override
  Widget build(BuildContext context) {
    const heights = [3, 5, 4, 7, 4, 6];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < heights.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              children: [
                for (var k = 0; k < heights[i]; k++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == 3 ? AppColors.gold : context.colors.primary.withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TipsCarousel extends StatefulWidget {
  const _TipsCarousel({required this.tips});
  final List<(IconData, String, String)> tips;

  @override
  State<_TipsCarousel> createState() => _TipsCarouselState();
}

class _TipsCarouselState extends State<_TipsCarousel> {
  final _controller = PageController(viewportFraction: 0.88);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.tips.length,
            padEnds: false,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (context, i) {
              final (icon, title, body) = widget.tips[i];
              return Padding(
                padding: const EdgeInsetsDirectional.only(start: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: AppColors.gold),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: context.text.titleSmall),
                              const SizedBox(height: 6),
                              Expanded(
                                child: Text(
                                  body,
                                  overflow: TextOverflow.fade,
                                  style: context.text.bodySmall?.copyWith(height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.tips.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? context.colors.primary : context.colors.outline,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
