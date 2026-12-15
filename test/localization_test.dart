import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ensures English and Arabic resources stay in sync.
void main() {
  Map<String, dynamic> load(String lang) =>
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

  final en = load('en');
  final ar = load('ar');
  Iterable<String> keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@'));

  test('every English key has an Arabic translation and vice versa', () {
    expect(keys(ar).toSet().difference(keys(en).toSet()), isEmpty);
    expect(keys(en).toSet().difference(keys(ar).toSet()), isEmpty);
  });

  test('no empty strings', () {
    for (final k in keys(en)) {
      expect((en[k] as String).trim(), isNotEmpty, reason: 'en:$k');
      expect((ar[k] as String).trim(), isNotEmpty, reason: 'ar:$k');
    }
  });

  test('placeholders match between languages', () {
    final ph = RegExp(r'\{(\w+)\}');
    for (final k in keys(en)) {
      final a = ph.allMatches(en[k] as String).map((m) => m[1]).toSet();
      final b = ph.allMatches(ar[k] as String).map((m) => m[1]).toSet();
      expect(b, a, reason: k);
    }
  });

  test('Arabic strings are actually Arabic', () {
    final arabic = RegExp('[؀-ۿ]');
    const brandOrCode = {'@@locale', 'currencyAed'};
    var nonArabic = 0;
    for (final k in keys(ar)) {
      if (brandOrCode.contains(k)) continue;
      if (!arabic.hasMatch(ar[k] as String)) nonArabic++;
    }
    expect(nonArabic, lessThan(3));
  });

  test('no emoji characters in any string', () {
    final emoji = RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true);
    for (final m in [en, ar]) {
      for (final k in keys(m)) {
        expect(emoji.hasMatch(m[k] as String), isFalse, reason: k);
      }
    }
  });
}
