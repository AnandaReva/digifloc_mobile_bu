import 'package:flutter_local_notifications/flutter_local_notifications.dart';


class LocalNotificationLogic {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Init plugin, panggil sekali di `main()`
  static Future<void> init() async {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
    );

    await _plugin.initialize(initSettings);
  }

  /// Show notifikasi
  static Future<void> showNotification(
    String title,
    String body, {
    String? type, // 🔔 tambahkan parameter type
  }) async {
    // Tentukan detail channel berdasarkan tipe notifikasi
    final String channelId = type == 'alert' ? 'alert_channel' : 'general_channel';
    final String channelName = type == 'alert' ? 'Alerts' : 'General Notifications';
    final String channelDescription = type == 'alert' ? 'Notifications with custom sound' : 'General app notifications';

    // kalau type = alert → pakai suara khusus
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      sound: type == "alert"
          ? const RawResourceAndroidNotificationSound('alarm')
          : null, // default sound
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    final notifDetails = NotificationDetails(android: androidDetails);

    await _plugin.show(
      0, // id notifikasi
      title,
      body,
      notifDetails,
    );
  }
}
