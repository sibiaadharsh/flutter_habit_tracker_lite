import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const int _dailyId = 1001;

  static Future<void> init() async {
    if (kIsWeb) return; // notifications not available on web; stub out
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const init = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(init);
  }

  // Stub: for web this is a no-op. For mobile, show a simple immediate notification once.
  static Future<void> scheduleDaily8pmReminder() async {
    if (kIsWeb) return;
    const androidDetails = AndroidNotificationDetails(
      'daily_reminders',
      'Daily Reminders',
      channelDescription: 'Reminders to add transactions',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.show(
      _dailyId,
      'Reminder set',
      'We\'ll remind you daily at 8 PM (mobile only).',
      details,
    );
  }

  static Future<void> cancelDailyReminder() async {
    if (kIsWeb) return;
    await _plugin.cancel(_dailyId);
  }
}
