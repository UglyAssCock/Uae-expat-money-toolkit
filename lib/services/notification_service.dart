import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Text of one notification, already localized.
typedef NotificationText = ({String title, String body});

/// Abstraction so reminders can be tested without the plugin.
abstract class ReminderScheduler {
  Future<void> init();
  Future<bool> requestPermission();
  Future<bool> notificationsEnabled();
  Future<void> scheduleAt(int id, DateTime localTime, NotificationText text);
  Future<void> cancel(int id);
  Future<void> cancelAll();
}

/// Local-only notifications. Uses inexact, battery-friendly alarms that do not
/// require the "Alarms & reminders" (exact alarm) permission: a reminder for
/// an expiry date does not need to-the-second precision. Android may delay
/// delivery slightly in battery-saving modes.
class LocalNotificationService implements ReminderScheduler {
  LocalNotificationService();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channelId = 'expiry_reminders';
  static const _channelName = 'Expiry reminders';
  static const _channelDescription =
      'Reminders for visa, Emirates ID, tenancy and insurance dates';

  @override
  Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Dubai'));
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> requestPermission() async {
    await init();
    try {
      return await _android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> notificationsEnabled() async {
    await init();
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> scheduleAt(int id, DateTime localTime, NotificationText text) async {
    await init();
    if (!_ready) return;
    final when = tz.TZDateTime(
      tz.local,
      localTime.year,
      localTime.month,
      localTime.day,
      localTime.hour,
      localTime.minute,
    );
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: when,
        title: text.title,
        body: text.body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Failed to schedule notification $id: $e');
    }
  }

  @override
  Future<void> cancel(int id) async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}

/// No-op scheduler for tests.
class FakeScheduler implements ReminderScheduler {
  final Map<int, (DateTime, NotificationText)> scheduled = {};
  bool permission = true;

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => permission;
  @override
  Future<bool> notificationsEnabled() async => permission;
  @override
  Future<void> scheduleAt(int id, DateTime t, NotificationText text) async =>
      scheduled[id] = (t, text);
  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
  @override
  Future<void> cancelAll() async => scheduled.clear();
}
