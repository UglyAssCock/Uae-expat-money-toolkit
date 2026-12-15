import 'package:expatmoneytoolkit/core/storage.dart';
import 'package:expatmoneytoolkit/data/reminders_repository.dart';
import 'package:expatmoneytoolkit/domain/common.dart';
import 'package:expatmoneytoolkit/domain/planner.dart';
import 'package:expatmoneytoolkit/domain/reminder.dart';
import 'package:expatmoneytoolkit/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dates', () {
    test('period split into years, months and days', () {
      final p = PeriodParts.between(DateTime(2020, 1, 15), DateTime(2023, 3, 10));
      expect([p.years, p.months, p.days], [3, 1, 23]);
    });

    test('daysBetween ignores time of day', () {
      expect(daysBetween(DateTime(2024, 3, 9, 23, 0), DateTime(2024, 3, 10, 1, 0)), 1);
      expect(daysBetween(DateTime(2024, 2, 28), DateTime(2024, 3, 1)), 2); // leap year
    });

    test('adding months clamps to month end', () {
      expect(SavingsGoalCalculator.addMonths(DateTime(2025, 1, 31), 1), DateTime.utc(2025, 2, 28));
      expect(SavingsGoalCalculator.addMonths(DateTime(2025, 11, 15), 3), DateTime.utc(2026, 2, 15));
    });

    test('months until a date rounds up partial months', () {
      expect(SavingsGoalCalculator.monthsUntil(DateTime(2026, 1, 10), DateTime(2026, 3, 20)), 3);
      expect(SavingsGoalCalculator.monthsUntil(DateTime(2026, 1, 10), DateTime(2026, 1, 9)), 0);
    });
  });

  group('Reminders', () {
    final r = Reminder(
      id: 3,
      type: ReminderType.visaExpiry,
      title: 'Visa',
      date: DateTime(2027, 6, 30),
      offsets: const [30, 7, 1],
    );

    test('schedules the day itself and each offset at 09:00', () {
      final s = r.schedule(DateTime(2027, 1, 1));
      expect(s.map((e) => e.$3), [0, 1, 7, 30]);
      expect(s.first.$2, DateTime(2027, 6, 30, 9));
      expect(s.last.$2, DateTime(2027, 5, 31, 9));
      expect(s.map((e) => e.$1).toSet().length, 4);
    });

    test('past fire times are skipped', () {
      final s = r.schedule(DateTime(2027, 6, 25));
      expect(s.map((e) => e.$3), [0, 1]);
    });

    test('json round-trip', () {
      final back = Reminder.fromJson(r.toJson())!;
      expect(back.id, r.id);
      expect(back.type, r.type);
      expect(back.date, DateTime(2027, 6, 30));
      expect(back.offsets, r.offsets);
    });

    test('repository persists, schedules and cancels', () async {
      final store = MemoryStore();
      final scheduler = FakeScheduler();
      final repo = RemindersRepository(store, scheduler);
      final future = Reminder(
        id: repo.nextId(),
        type: ReminderType.emiratesIdExpiry,
        title: '',
        date: DateTime.now().add(const Duration(days: 60)),
        offsets: const [30, 14],
      );
      await repo.save(future, (rem, d) => (title: 't', body: 'b $d'));
      expect(repo.all.length, 1);
      expect(scheduler.scheduled.length, 3);

      await repo.delete(future);
      expect(repo.all, isEmpty);
      expect(scheduler.scheduled, isEmpty);
    });
  });
}
