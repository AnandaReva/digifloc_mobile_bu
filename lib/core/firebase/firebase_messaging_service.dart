import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/notification_service.dart';

class FirebaseMessagingService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    const functionName = "FirebaseMessagingService.initialize";
    Logger.info(functionName, "🔥 Initializing Firebase Messaging Service...");

    // Request permission for iOS and Android 13+
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      Logger.info(functionName, "✅ User granted notification permission");
    } else {
      Logger.warning(functionName, "⚠️ User declined or has not accepted notification permission");
    }

    // Get the FCM token
    final String? fcmToken = await _firebaseMessaging.getToken();
    if (fcmToken != null) {
      Logger.info(functionName, "🔑 Firebase Messaging Token: $fcmToken");
      // You can send this token to your server if needed
    } else {
      Logger.error(functionName, "❌ Failed to get FCM token.");
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      Logger.info(functionName, "📬 Got a message whilst in the foreground!");
      Logger.info(functionName, "Message data: ${message.data}");

      if (message.notification != null) {
        Logger.info(functionName, 'Message also contained a notification: ${message.notification}');
        NotificationService().showNotification(
          message.notification!.title ?? 'No Title',
          message.notification!.body ?? 'No Body',
        );
      }
    });

    Logger.info(functionName, "✅ Firebase Messaging Service initialized successfully.");
  }
}
