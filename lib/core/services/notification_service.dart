import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const windows = WindowsInitializationSettings(
        appName: 'Just Todo', appUserModelId: 'com.justtodo.app');
    const settings = InitializationSettings(android: android, windows: windows);
    await _plugin.initialize(settings);
  }

  static Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    await _plugin.schedule(
      id,
      title,
      body,
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'just_todo_reminders',
          '提醒',
          importance: Importance.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleModeExactAllowWhileIdle,
    );
  }

  static Future<void> cancelReminder(int id) => _plugin.cancel(id);
}
