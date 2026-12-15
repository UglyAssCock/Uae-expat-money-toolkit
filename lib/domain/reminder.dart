import 'common.dart';

enum ReminderType {
  visaExpiry,
  emiratesIdExpiry,
  tenancyExpiry,
  insuranceRenewal,
  other,
}

/// Days-before options offered in the UI.
const List<int> kReminderOffsets = [30, 14, 7, 1];

class Reminder {
  const Reminder({
    required this.id,
    required this.type,
    required this.title,
    required this.date,
    required this.offsets,
    this.note = '',
  });

  /// Positive integer; notification ids are derived from it.
  final int id;
  final ReminderType type;
  final String title;

  /// The expiry / renewal date.
  final DateTime date;

  /// Days before [date] to notify. The day itself is always notified.
  final List<int> offsets;
  final String note;

  Reminder copyWith({
    ReminderType? type,
    String? title,
    DateTime? date,
    List<int>? offsets,
    String? note,
  }) =>
      Reminder(
        id: id,
        type: type ?? this.type,
        title: title ?? this.title,
        date: date ?? this.date,
        offsets: offsets ?? this.offsets,
        note: note ?? this.note,
      );

  int daysLeft(DateTime today) => daysBetween(today, date);

  /// Notification fire times (local wall-clock, at [hour]:00) that are still
  /// in the future relative to [now]. Index 0 is the day itself.
  List<(int notificationId, DateTime when, int daysBefore)> schedule(
    DateTime now, {
    int hour = 9,
  }) {
    final out = <(int, DateTime, int)>[];
    final all = [0, ...offsets.where((o) => o > 0).toSet().toList()..sort()];
    for (var k = 0; k < all.length && k < 10; k++) {
      final d = all[k];
      final day = DateTime(date.year, date.month, date.day)
          .subtract(Duration(days: d));
      final when = DateTime(day.year, day.month, day.day, hour);
      if (when.isAfter(now)) out.add((id * 10 + k, when, d));
    }
    return out;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'offsets': offsets,
        'note': note,
      };

  static Reminder? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      return Reminder(
        id: (raw['id'] as num).toInt(),
        type: ReminderType.values.firstWhere(
          (t) => t.name == raw['type'],
          orElse: () => ReminderType.other,
        ),
        title: raw['title'] as String? ?? '',
        date: DateTime.parse(raw['date'] as String),
        offsets: (raw['offsets'] as List?)?.whereType<num>().map((e) => e.toInt()).toList() ??
            const [],
        note: raw['note'] as String? ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
