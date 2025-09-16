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
    // kalau type = alert → pakai suara khusus
    final androidDetails = AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      channelDescription: 'channel description',
      importance: Importance.high,
      priority: Priority.high,
      sound: type == "alert"
          ? const RawResourceAndroidNotificationSound('alert') // raw/alert.wav
          : null, // default sound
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
