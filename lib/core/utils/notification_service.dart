import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const functionName = "NotificationService.initialize";
    Logger.info(functionName, "🔔 Initializing Notification Service...");

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    try {
      await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
      Logger.info(functionName, "✅ Notification Service initialized successfully.");
    } catch (e) {
      Logger.error(functionName, "❌ Failed to initialize Notification Service: $e");
    }
  }

  Future<void> showNotification(String title, String body) async {
    const functionName = "NotificationService.showNotification";
    Logger.info(functionName, "Displaying notification with title: '$title'");

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'high_importance_channel_v2', // id
      'High Importance Notifications', // title
      channelDescription: 'This channel is used for important notifications.', // description
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      showWhen: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    try {
      await _flutterLocalNotificationsPlugin.show(
        0,
        title,
        body,
        platformChannelSpecifics,
      );
      Logger.info(functionName, "✅ Notification shown successfully.");
    } catch (e) {
      Logger.error(functionName, "❌ Failed to show notification: $e");
    }
  }
}
