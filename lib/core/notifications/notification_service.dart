import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminders.dart';

/// Schedules the device notifications for the current [Reminder]s.
///
/// Only Android is supported; on every other platform (and in tests) all
/// calls do nothing. Notifications are inexact on purpose, so the app needs
/// no exact-alarm permission.
class NotificationService {
  static const _channelId = 'reminders';
  static const _maxScheduled = 50;

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  Future<void> _queue = Future.value();
  bool _askedPermission = false;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Replaces all pending notifications with [reminders]. Calls run one
  /// after another, so a fast series of changes cannot interleave.
  Future<void> sync(List<Reminder> reminders, {required String channelName}) {
    if (!_supported) return Future.value();
    _queue = _queue.then((_) => _run(reminders, channelName));
    return _queue;
  }

  Future<void> _init() => _ready ??= _plugin
      .initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      )
      .then((_) {});

  Future<void> _run(List<Reminder> reminders, String channelName) async {
    try {
      await _init();
      await _plugin.cancelAllPendingNotifications();
      if (reminders.isEmpty) return;
      await _askPermission();

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      final now = DateTime.now();
      var id = 0;
      for (final r in reminders) {
        if (!r.fireAt.isAfter(now)) continue;
        if (id >= _maxScheduled) break;
        await _plugin.zonedSchedule(
          id++,
          r.title,
          r.body,
          // The same instant expressed in UTC: no time zone data needed.
          tz.TZDateTime.from(r.fireAt, tz.UTC),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Reminder sync failed: $e');
    }
  }

  Future<void> _askPermission() async {
    if (_askedPermission) return;
    _askedPermission = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }
}
