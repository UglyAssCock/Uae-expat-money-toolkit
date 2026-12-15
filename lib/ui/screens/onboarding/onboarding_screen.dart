import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/charts.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  static const _count = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pages = [
      (l.onb1Title, l.onb1Body, const _IllustrationWelcome()),
      (l.onb2Title, l.onb2Body, const _IllustrationSalary()),
      (l.onb3Title, l.onb3Body, const _IllustrationExpenses()),
      (l.onb4Title, l.onb4Body, const _IllustrationDecisions()),
    ];
    final last = _page == _count - 1;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _go(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    AnimatedOpacity(
                      opacity: _page > 0 ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: IconButton(
                        tooltip: l.back,
                        onPressed: _page > 0 ? () => _go(_page - 1) : null,
                        icon: const BackButtonIcon(),
                      ),
                    ),
                    const Spacer(),
                    if (!last)
                      TextButton(
                        key: const Key('onboardingSkip'),
                        onPressed: widget.onDone,
                        child: Text(l.skip),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _count,
                  onPageChanged: (p) => setState(() => _page = p),
                  itemBuilder: (context, i) {
                    final (title, body, art) = pages[i];
                    return LayoutBuilder(
                      builder: (context, c) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: c.maxHeight),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: SizedBox(
                                  height: math.min(300, c.maxHeight * 0.48),
                                  child: AspectRatio(aspectRatio: 1, child: art),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                title,
                                style: context.text.headlineMedium?.copyWith(
                                  color: context.colors.primary,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                body,
                                style: context.text.bodyLarge?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                  height: 1.5,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _count; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _page ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? context.colors.primary : context.colors.outline,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('onboardingNext'),
                        onPressed: last ? widget.onDone : () => _go(_page + 1),
                        child: Text(last ? l.getStarted : l.next),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.noAccountNeeded,
                      style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vector illustrations built from shapes (no image assets, no emojis).

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        FractionallySizedBox(
          widthFactor: 0.92,
          heightFactor: 0.92,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.primaryContainer.withValues(alpha: 0.6),
            ),
          ),
        ),
        FractionallySizedBox(
          widthFactor: 0.62,
          heightFactor: 0.62,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.35), width: 2),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _IllustrationWelcome extends StatelessWidget {
  const _IllustrationWelcome();

  @override
  Widget build(BuildContext context) {
    return _Backdrop(
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: -0.22,
              child: Transform.translate(
                offset: Offset(w * 0.06, -w * 0.04),
                child: _card(w, AppColors.emeraldDeep, Colors.white),
              ),
            ),
            Transform.rotate(
              angle: -0.08,
              child: Transform.translate(
                offset: Offset(-w * 0.04, w * 0.08),
                child: _card(w, AppColors.lime, AppColors.emeraldDeep, logo: true),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _card(double w, Color bg, Color fg, {bool logo = false}) => Container(
        width: w * 0.62,
        height: w * 0.39,
        padding: EdgeInsets.all(w * 0.04),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(w * 0.05),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (logo) AppLogo(size: w * 0.09) else Icon(Icons.memory_rounded, color: AppColors.gold, size: w * 0.08),
                  const Spacer(),
                  Icon(Icons.contactless_outlined, color: fg.withValues(alpha: 0.7), size: w * 0.07),
                ],
              ),
              const Spacer(),
              Text('AED 7,500.00',
                  style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: w * 0.06, fontFamily: 'Manrope')),
              SizedBox(height: w * 0.015),
              Row(children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    margin: EdgeInsets.only(right: w * 0.015),
                    width: w * 0.08,
                    height: w * 0.012,
                    color: fg.withValues(alpha: 0.35),
                  ),
              ]),
            ],
          ),
        ),
      );
}

class _IllustrationSalary extends StatelessWidget {
  const _IllustrationSalary();

  @override
  Widget build(BuildContext context) {
    return _Backdrop(
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return Container(
          width: w * 0.68,
          padding: EdgeInsets.all(w * 0.05),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(w * 0.06),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Icon(Icons.payments_outlined, color: context.colors.primary, size: w * 0.08),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: w * 0.01),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.trending_up_rounded, color: AppColors.gold, size: w * 0.05),
                ),
              ]),
              SizedBox(height: w * 0.05),
              SizedBox(
                height: w * 0.28,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (h, gold) in const [(0.45, false), (0.6, false), (0.5, false), (0.8, true), (0.65, false), (0.95, false)])
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: w * 0.008),
                          child: FractionallySizedBox(
                            heightFactor: h,
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              decoration: BoxDecoration(
                                color: gold ? AppColors.gold : context.colors.primary,
                                borderRadius: BorderRadius.circular(w * 0.03),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _IllustrationExpenses extends StatelessWidget {
  const _IllustrationExpenses();

  @override
  Widget build(BuildContext context) {
    final icons = [
      Icons.apartment_rounded,
      Icons.bolt_rounded,
      Icons.directions_bus_rounded,
      Icons.badge_rounded,
      Icons.shopping_basket_rounded,
      Icons.wifi_rounded,
    ];
    return _Backdrop(
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final r = w * 0.34;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: w * 0.3,
              height: w * 0.3,
              decoration: BoxDecoration(
                color: AppColors.emeraldDeep,
                borderRadius: BorderRadius.circular(w * 0.08),
              ),
              child: Icon(Icons.home_rounded, color: AppColors.gold, size: w * 0.15),
            ),
            for (var i = 0; i < icons.length; i++)
              Transform.translate(
                offset: Offset(
                  r * math.cos(i * math.pi * 2 / icons.length - math.pi / 2),
                  r * math.sin(i * math.pi * 2 / icons.length - math.pi / 2),
                ),
                child: Container(
                  width: w * 0.15,
                  height: w * 0.15,
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)],
                  ),
                  child: Icon(icons[i], color: context.colors.primary, size: w * 0.07),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _IllustrationDecisions extends StatelessWidget {
  const _IllustrationDecisions();

  @override
  Widget build(BuildContext context) {
    return _Backdrop(
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return Container(
          padding: EdgeInsets.all(w * 0.05),
          decoration: BoxDecoration(
            color: context.colors.surface,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20)],
          ),
          child: DonutChart(
            size: w * 0.5,
            showLegend: false,
            segments: const [
              ChartSegment('a', 38, AppColors.emerald),
              ChartSegment('b', 22, AppColors.gold),
              ChartSegment('c', 16, Color(0xFF3F7FD9)),
              ChartSegment('d', 24, AppColors.emeraldBright),
            ],
            center: Icon(Icons.insights_rounded, color: context.colors.primary, size: w * 0.12),
          ),
        );
      }),
    );
  }
}
