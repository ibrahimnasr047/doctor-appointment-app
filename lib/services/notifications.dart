// lib/services/notifications.dart
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationsService {
  NotificationsService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  /// Toggle to enable/disable real notifications (tests set this to false).
  static bool enabled = true;

  /// Back-compat for tests that call `NotificationsService.testMode = true`.
  /// When `true`, we disable notifications.
  static set testMode(bool v) => enabled = !v;
  static bool get testMode => !enabled;

  static bool get _shouldUsePlugin {
    if (!enabled) return false;
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      // On test VM, Platform.* may throw; just treat as disabled.
      return false;
    }
  }

  static Future<void> _ensureInit() async {
    if (!_shouldUsePlugin || _initialized) return;
    WidgetsFlutterBinding.ensureInitialized();
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const init = InitializationSettings(android: androidInit, iOS: iosInit);

    await _plugin.initialize(init);
    _initialized = true;
  }

  static Future<void> scheduleAppointmentNotification({
    required String appointmentId,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    if (!_shouldUsePlugin) return;
    await _ensureInit();

    final int id = appointmentId.hashCode & 0x7fffffff;

    final android = AndroidNotificationDetails(
      'appointments',
      'Appointments',
      channelDescription: 'Appointment reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const ios = DarwinNotificationDetails();
    final details = NotificationDetails(android: android, iOS: ios);

    final tzTime = tz.TZDateTime.from(scheduledAt, tz.local);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  static Future<void> cancelAppointmentNotification(String appointmentId) async {
    if (!_shouldUsePlugin) return;
    await _ensureInit();
    final int id = appointmentId.hashCode & 0x7fffffff;
    await _plugin.cancel(id);
  }
}
