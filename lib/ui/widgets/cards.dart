import 'package:material_ui/material_ui.dart';

import '../../app_scope.dart';
import '../../core/app_theme.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: context.text.titleMedium),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: context.text.bodySmall
                                ?.copyWith(color: context.colors.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 14),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Big number with dimmed decimals, inspired by modern banking dashboards.
class BigAmount extends StatelessWidget {
  const BigAmount({
    super.key,
    required this.value,
    this.color,
    this.size = 34,
    this.currencyLabel,
  });

  final double value;
  final Color? color;
  final double size;
  final String? currencyLabel;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final full = fmt.number(value);
    final dot = full.lastIndexOf('.');
    final whole = dot < 0 ? full : full.substring(0, dot);
    final dec = dot < 0 ? '' : full.substring(dot);
    final c = color ?? context.colors.onSurface;
    final cur = currencyLabel ?? context.l10n.currencyAed;
    final curStyle = TextStyle(
      fontSize: size * 0.42,
      fontWeight: FontWeight.w700,
      color: c.withValues(alpha: 0.7),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text.rich(
          TextSpan(children: [
            if (!fmt.languageCode.startsWith('ar')) TextSpan(text: '$cur ', style: curStyle),
            TextSpan(
              text: whole,
              style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: c,
              ),
            ),
            TextSpan(
              text: dec,
              style: TextStyle(
                fontSize: size * 0.7,
                fontWeight: FontWeight.w700,
                color: c.withValues(alpha: 0.45),
              ),
            ),
            if (fmt.languageCode.startsWith('ar')) TextSpan(text: ' $cur', style: curStyle),
          ]),
        ),
      ),
    );
  }
}

/// Dark emerald hero card that shows the main result of a tool.
class HeroResult extends StatelessWidget {
  const HeroResult({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.chips = const [],
    this.negative = false,
  });

  final String label;
  final double value;
  final String? caption;
  final List<String> chips;
  final bool negative;

  @override
  Widget build(BuildContext context) {
    final fc = FinanceColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: fc.heroBg,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -30,
            top: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.18), width: 18),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: fc.heroFg.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              BigAmount(
                value: value,
                color: negative ? const Color(0xFFFF9C9C) : fc.heroFg,
              ),
              if (caption != null) ...[
                const SizedBox(height: 6),
                Text(
                  caption!,
                  style: context.text.bodySmall
                      ?.copyWith(color: fc.heroFg.withValues(alpha: 0.7)),
                ),
              ],
              if (chips.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in chips)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
                        ),
                        child: Text(
                          c,
                          style: context.text.labelMedium?.copyWith(
                            color: AppColors.goldSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class KeyValueRow {
  const KeyValueRow(this.label, this.value,
      {this.emphasis = false, this.color, this.hint});
  final String label;
  final String value;
  final bool emphasis;
  final Color? color;
  final String? hint;
}

/// Itemized breakdown table.
class BreakdownCard extends StatelessWidget {
  const BreakdownCard({super.key, required this.title, required this.rows, this.footer});
  final String title;
  final List<KeyValueRow> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0 && rows[i].emphasis) const Divider(height: 18),
            _row(context, rows[i]),
          ],
          if (footer != null) ...[const SizedBox(height: 10), footer!],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, KeyValueRow r) {
    final style = r.emphasis
        ? context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)
        : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.label, style: style?.copyWith(
                  color: r.emphasis ? null : context.colors.onSurfaceVariant,
                )),
                if (r.hint != null)
                  Text(r.hint!,
                      style: context.text.bodySmall
                          ?.copyWith(color: context.colors.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              r.value,
              textAlign: TextAlign.end,
              style: style?.copyWith(color: r.color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

enum NoteTone { info, warning, success }

class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.text, this.tone = NoteTone.info, this.title});
  final String text;
  final String? title;
  final NoteTone tone;

  @override
  Widget build(BuildContext context) {
    final fc = FinanceColors.of(context);
    final color = switch (tone) {
      NoteTone.info => context.colors.primary,
      NoteTone.warning => fc.warning,
      NoteTone.success => fc.positive,
    };
    final icon = switch (tone) {
      NoteTone.info => Icons.info_outline_rounded,
      NoteTone.warning => Icons.warning_amber_rounded,
      NoteTone.success => Icons.check_circle_outline_rounded,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(title!, style: context.text.titleSmall),
                  ),
                Text(text, style: context.text.bodySmall?.copyWith(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotesList extends StatelessWidget {
  const NotesList({super.key, required this.title, required this.notes});
  final String title;
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return SectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final n in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(n, style: context.text.bodySmall?.copyWith(height: 1.45)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Standard disclaimer shown on every tool.
class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({super.key, this.extra});
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return NoteCard(
      tone: NoteTone.warning,
      title: l.disclaimerTitle,
      text: extra == null ? l.disclaimerText : '$extra\n\n${l.disclaimerText}',
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final fc = FinanceColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fc.negative.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: fc.negative),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}

/// Placeholder shown before the user has entered enough data.
class EmptyResult extends StatelessWidget {
  const EmptyResult({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.colors.outlineVariant),
        color: context.colors.surface,
      ),
      child: Column(
        children: [
          Icon(Icons.calculate_outlined, size: 34, color: context.colors.primary),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.color, this.icon});
  final String label;
  final String value;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color ?? context.colors.primary),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: context.text.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-column grid of stat tiles.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      rows.add(IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: tiles[i]),
            const SizedBox(width: 10),
            Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox()),
          ],
        ),
      ));
    }
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          rows[i],
        ],
      ],
    );
  }
}

class ProgressBarRow extends StatelessWidget {
  const ProgressBarRow({super.key, required this.label, required this.value, required this.progress, this.color});
  final String label;
  final String value;
  final double progress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.bodyMedium)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(value, textAlign: TextAlign.end, style: context.text.labelLarge),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress.clamp(0, 1).toDouble(),
            minHeight: 8,
            color: color ?? context.colors.primary,
            backgroundColor: context.colors.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}
