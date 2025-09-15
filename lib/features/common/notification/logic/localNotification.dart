import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseMessage {
  final msgService = FirebaseMessaging.instance;

  /// Init FCM, return (token, error)
  Future<(String?, String?)> initFCM() async {
    try {
      await msgService.requestPermission();

      var token = await msgService.getToken();
      Logger.info("initFCM - token: ", token);

      FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
      FirebaseMessaging.onMessage.listen((msg) {
        handleNotification(msg);
      });

      return (token, null);
    } catch (e) {
      Logger.info("initFCM - error: ", e.toString());
      return (null, e.toString());
    }
  }

  /* {id: 664, type: alert, title: ⚠️ Suhu Air Tidak Aman, message: Suhu air saat ini 33.38°C. Jagalah suhu antara 28.0°C – 32.0°C untuk pertumbuhan optimal., timestamp: 1756962950, read_timestamp: 0, sent_timestamp: 0, st: 2}, {id: 661, type: alert, title: ⚠️ Suhu Air Tidak Aman, message: Suhu air saat ini 33.38°C. Jagalah suhu antara 28.0°C – 32.0°C untuk pertumbuhan optimal., timestamp: 1756962940, read_timestamp: 0, sent_timestamp: 0, st: 2},  */
  /// Handle pesan, return (title, body, error)
  Future<(String, String, String?)> handleNotification(
    RemoteMessage msg,
  ) async {
    try {
      var title = msg.notification?.title ?? "Unknown title";
      var body = msg.notification?.body ?? "No body";

      // ambil type dari data (bukan dari msg.notification)
      var type = msg.data["type"] ?? "default";

      Logger.info("handleNotification", 'Notification Title: $title');
      Logger.info("handleNotification", 'Notification Body: $body');
      Logger.info("handleNotification", 'Notification Type: $type');

      await LocalNotification.showNotification(title, body, type: type);

      return (title, body, null);
    } catch (e) {
      return ("", "", e.toString());
    }
  }

  /// Background handler wajib top-level/static → wrapper ke handleNotification
  static Future<void> _backgroundHandler(RemoteMessage msg) async {
    final fcm = FirebaseMessage();
    await fcm.handleNotification(msg);
  }
}

class LocalNotification {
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
