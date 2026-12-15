import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app_scope.dart';

class ChartSegment {
  const ChartSegment(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

/// Rounded-segment donut chart with a legend.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.segments,
    this.center,
    this.size = 170,
    this.showLegend = true,
    this.valueLabel,
  });

  final List<ChartSegment> segments;
  final Widget? center;
  final double size;
  final bool showLegend;
  final String Function(double)? valueLabel;

  @override
  Widget build(BuildContext context) {
    final visible = segments.where((s) => s.value > 0).toList();
    final total = visible.fold(0.0, (a, s) => a + s.value);
    final chart = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(
          visible,
          track: context.colors.surfaceContainerHighest,
        ),
        child: Center(child: center),
      ),
    );
    if (!showLegend) return chart;
    return Column(
      children: [
        chart,
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final s in visible)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${s.label} ${total > 0 ? context.fmt.percent(s.value / total * 100) : ''}',
                      style: context.text.labelMedium,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, {required this.track});
  final List<ChartSegment> segments;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.12;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    final total = segments.fold(0.0, (a, s) => a + s.value);
    if (total <= 0) return;
    const gap = 0.06;
    var start = -math.pi / 2;
    for (final s in segments) {
      final sweep = s.value / total * math.pi * 2;
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = segments.length > 1 ? StrokeCap.round : StrokeCap.butt
        ..color = s.color;
      final drawSweep = segments.length > 1 ? math.max(0.001, sweep - gap - stroke / rect.width) : sweep;
      canvas.drawArc(rect, start + (segments.length > 1 ? gap / 2 + stroke / rect.width / 2 : 0), drawSweep, false, p);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.segments != segments || old.track != track;
}

/// Vertical stacked bars; each bar is a list of values using [colors].
class StackedBarChart extends StatelessWidget {
  const StackedBarChart({
    super.key,
    required this.labels,
    required this.values,
    required this.colors,
    this.highlight,
    this.height = 200,
    this.formatValue,
  });

  final List<String> labels;
  final List<List<double>> values;
  final List<Color> colors;
  final int? highlight;
  final double height;
  final String Function(double)? formatValue;

  @override
  Widget build(BuildContext context) {
    final totals = [for (final v in values) v.fold(0.0, (a, b) => a + b)];
    final maxTotal = totals.isEmpty ? 0.0 : totals.reduce(math.max);
    return SizedBox(
      height: height + 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (formatValue != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatValue!(totals[i]),
                          style: context.text.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: i == highlight ? context.colors.primary : null,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: maxTotal <= 0 ? 4 : math.max(4, totals[i] / maxTotal * height),
                        child: Column(
                          verticalDirection: VerticalDirection.up,
                          children: [
                            for (var k = 0; k < values[i].length; k++)
                              if (values[i][k] > 0)
                                Expanded(
                                  flex: math.max(1, (values[i][k] * 1000 / math.max(1, totals[i])).round()),
                                  child: Container(color: colors[k % colors.length]),
                                ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 18,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labels[i],
                          style: context.text.labelSmall?.copyWith(
                            fontWeight: i == highlight ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Simple horizontal bars comparing a few values (e.g. job offers).
class HorizontalBars extends StatelessWidget {
  const HorizontalBars({super.key, required this.items, required this.format, this.highlight});
  final List<(String, double)> items;
  final String Function(double) format;
  final int? highlight;

  @override
  Widget build(BuildContext context) {
    final maxV = items.isEmpty ? 0.0 : items.map((e) => e.$2).reduce(math.max);
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(items[i].$1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                              fontWeight: i == highlight ? FontWeight.w800 : FontWeight.w500)),
                    ),
                    Text(format(items[i].$2), style: context.text.labelLarge),
                  ],
                ),
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, c) => Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      height: 12,
                      width: maxV <= 0 ? 0 : math.max(6, c.maxWidth * items[i].$2 / maxV),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: i == highlight
                            ? context.colors.primary
                            : context.colors.primary.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
