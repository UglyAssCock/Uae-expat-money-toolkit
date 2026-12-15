import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_scope.dart';
import '../../core/format.dart';
import '../../domain/common.dart';
import '../../l10n/gen/app_localizations.dart';

String issueText(AppLocalizations l, InputIssue issue) => switch (issue) {
      InputIssue.required => l.errRequired,
      InputIssue.negative => l.errNegative,
      InputIssue.mustBePositive => l.errPositive,
      InputIssue.endBeforeStart => l.errEndBeforeStart,
      InputIssue.futureStart => l.errFutureStart,
      InputIssue.tooLarge => l.errTooLarge,
      InputIssue.percentOutOfRange => l.errOutOfRange,
      InputIssue.dateOutsideService => l.errDateOutsideService,
    };

/// A group of numeric text controllers addressed by key, with a single
/// change callback. Keeps tool screens free of controller boilerplate.
class NumberFields {
  NumberFields(this.onChanged);
  final VoidCallback onChanged;
  final Map<String, TextEditingController> _c = {};

  TextEditingController operator [](String key) => _c.putIfAbsent(key, () {
        final c = TextEditingController();
        c.addListener(onChanged);
        return c;
      });

  double? value(String key) => parseAmount(this[key].text);

  void set(String key, double? v, {int decimals = 2}) {
    final c = this[key];
    final text = v == null
        ? ''
        : (v == v.roundToDouble()
            ? v.toStringAsFixed(0)
            : v.toStringAsFixed(decimals));
    if (c.text != text) c.text = text;
  }

  Map<String, Object?> toJson() => {for (final e in _c.entries) e.key: e.value.text};

  void restore(Map<String, Object?> json) {
    for (final e in json.entries) {
      if (e.value is String) this[e.key].text = e.value as String;
    }
  }

  void clear() {
    for (final c in _c.values) {
      c.clear();
    }
  }

  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
  }
}

final _numberFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'[0-9٠-٩۰-۹.,٫٬]'),
);

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.helper,
    this.errorText,
    this.isPercent = false,
    this.integer = false,
    this.estimate = false,
  });

  final TextEditingController controller;
  final String label;

  /// Defaults to "AED" (or "%" when [isPercent]).
  final String? suffix;
  final String? helper;
  final String? errorText;
  final bool isPercent;
  final bool integer;

  /// Shows an "Estimate" tag to make clear the prefilled value is not official.
  final bool estimate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final suffixText = suffix ?? (isPercent ? '%' : l.currencyAed);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      inputFormatters: [_numberFormatter],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
        errorText: errorText,
        errorMaxLines: 2,
        suffixIcon: estimate
            ? Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Tooltip(
                  message: l.estimateTooltip,
                  child: Icon(Icons.info_outline_rounded,
                      size: 18, color: context.colors.onSurfaceVariant),
                ),
              )
            : null,
        suffixText: suffixText,
        suffixIconConstraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      ),
    );
  }
}

/// Two fields side by side on wide screens, stacked on narrow ones.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 360) {
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: children[i]),
          ],
        ],
      );
    });
  }
}

/// Spaced vertical list of form fields.
class FieldColumn extends StatelessWidget {
  const FieldColumn({super.key, required this.children, this.gap = 12});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      );
}

class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      isExpanded: true,
      borderRadius: BorderRadius.circular(16),
      decoration: InputDecoration(labelText: label),
      items: [
        for (final i in items)
          DropdownMenuItem<T>(
            value: i,
            child: Text(itemLabel(i), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

/// Wrap of choice chips for small option sets.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.title,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(title!, style: context.text.labelLarge),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in values)
              ChoiceChip(
                label: Text(label(v)),
                selected: v == selected,
                showCheckmark: false,
                selectedColor: context.colors.primaryContainer,
                onSelected: (_) => onSelected(v),
              ),
          ],
        ),
      ],
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final now = DateTime.now();
        final first = firstDate ?? DateTime(1970);
        final last = lastDate ?? DateTime(now.year + 30);
        var initial = value ?? now;
        if (initial.isBefore(first)) initial = first;
        if (initial.isAfter(last)) initial = last;
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: first,
          lastDate: last,
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: const Icon(Icons.calendar_month_rounded),
        ),
        child: Text(
          value == null ? l.selectDate : context.fmt.date(value!),
          style: context.text.bodyLarge,
        ),
      ),
    );
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: context.text.bodyLarge),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Integer stepper (e.g. number of cheques, family members).
class Stepper2 extends StatelessWidget {
  const Stepper2({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      decoration: BoxDecoration(
        color: context.theme.inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodyLarge)),
          IconButton(
            tooltip: '-',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: context.text.titleMedium,
            ),
          ),
          IconButton(
            tooltip: '+',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}
