import 'package:intl/intl.dart';

/// Number, currency and date formatting. Digits are always Western Arabic
/// (0-9), which is the standard for amounts and prices in the UAE in both
/// English and Arabic.
class Fmt {
  Fmt(this.languageCode);

  final String languageCode;

  bool get _ar => languageCode == 'ar';

  static final NumberFormat _two = NumberFormat('#,##0.00', 'en');
  static final NumberFormat _zero = NumberFormat('#,##0', 'en');
  static final NumberFormat _pct = NumberFormat('#,##0.#', 'en');

  /// Plain grouped number with 2 decimals, e.g. 7,500.00
  String number(double v, {int decimals = 2}) =>
      (decimals == 0 ? _zero : _two).format(_clean(v));

  /// AED 7,500.00 (English) or 7,500.00 درهم (Arabic).
  String aed(double v, {int decimals = 2}) {
    final n = number(v, decimals: decimals);
    return _ar ? '$n درهم' : 'AED $n';
  }

  /// Generic currency by ISO code, e.g. "INR 1,234.00" / "1,234.00 INR".
  String currency(double v, String code, {int decimals = 2}) {
    final n = number(v, decimals: decimals);
    if (code == 'AED') return aed(v, decimals: decimals);
    return _ar ? '$n $code' : '$code $n';
  }

  String percent(double v) => '${_pct.format(_clean(v))}%';

  String date(DateTime d) =>
      DateFormat.yMMMd(_ar ? 'ar' : 'en').format(d).replaceAllMapped(
            RegExp('[٠-٩]'),
            (m) => (m[0]!.codeUnitAt(0) - 0x0660).toString(),
          );

  static double _clean(double v) => v.isFinite ? (v == 0 ? 0 : v) : 0;
}

/// Parses user-entered numbers. Accepts grouping commas, spaces and
/// Arabic-Indic / Eastern Arabic-Indic digits. Returns null when empty or
/// invalid.
double? parseAmount(String? raw) {
  if (raw == null) return null;
  var s = raw.trim();
  if (s.isEmpty) return null;
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.write(r - 0x0660);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      b.write(r - 0x06F0);
    } else if (r == 0x066B) {
      b.write('.'); // Arabic decimal separator
    } else if (r == 0x066C || r == 0x2C /* , */ || r == 0x20) {
      // grouping separators: skip
    } else {
      b.writeCharCode(r);
    }
  }
  s = b.toString();
  final v = double.tryParse(s);
  if (v == null || !v.isFinite) return null;
  return v;
}
