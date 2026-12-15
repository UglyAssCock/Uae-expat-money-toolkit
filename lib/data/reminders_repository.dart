import 'package:material_ui/material_ui.dart';

import '../core/storage.dart';
import '../domain/reminder.dart';
import '../services/notification_service.dart';

/// Builds localized notification text for a reminder fire.
typedef ReminderTextBuilder = NotificationText Function(
    Reminder reminder, int daysBefore);

class RemindersRepository extends ChangeNotifier {
  RemindersRepository(this._store, this._scheduler);

  final KeyValueStore _store;
  final ReminderScheduler _scheduler;

  ReminderScheduler get scheduler => _scheduler;

  List<Reminder> get all {
    final raw = _store.getJson(StoreKeys.reminders);
    if (raw is! List) return const [];
    final list = raw.map(Reminder.fromJson).whereType<Reminder>().toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  int nextId() {
    final ids = all.map((r) => r.id);
    // Notification ids are id*10+k; keep them well inside 32-bit range.
    final maxId = ids.isEmpty ? 0 : ids.reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }

  Future<void> _persist(List<Reminder> list) => _store.setJson(
      StoreKeys.reminders, list.map((r) => r.toJson()).toList());

  Future<void> _cancelFor(Reminder r) async {
    for (var k = 0; k < 10; k++) {
      await _scheduler.cancel(r.id * 10 + k);
    }
  }

  Future<void> _scheduleFor(Reminder r, ReminderTextBuilder text) async {
    for (final (id, at, daysBefore) in r.schedule(DateTime.now())) {
      await _scheduler.scheduleAt(id, at, text(r, daysBefore));
    }
  }

  Future<void> save(Reminder r, ReminderTextBuilder text) async {
    final list = all.where((e) => e.id != r.id).toList()..add(r);
    await _persist(list);
    await _cancelFor(r);
    await _scheduleFor(r, text);
    notifyListeners();
  }

  Future<void> delete(Reminder r) async {
    await _persist(all.where((e) => e.id != r.id).toList());
    await _cancelFor(r);
    notifyListeners();
  }

  /// Re-creates all scheduled notifications (e.g. after a language change).
  Future<void> rescheduleAll(ReminderTextBuilder text) async {
    for (final r in all) {
      await _cancelFor(r);
      await _scheduleFor(r, text);
    }
  }

  Future<void> clearAll() async {
    await _scheduler.cancelAll();
    await _store.remove(StoreKeys.reminders);
    notifyListeners();
  }
}
