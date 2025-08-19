import 'package:digifloc_mobile_service/business/notification/localNotification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';

class FirebaseMessage {
  final msgService = FirebaseMessaging.instance;

  initFCM() async {
    await msgService.requestPermission();

    var token = await msgService.getToken();

    Logger.info("initFCM - token: ", token);

    FirebaseMessaging.onBackgroundMessage(handleNotification);
    FirebaseMessaging.onMessage.listen(handleNotification);
  }
}

Future<void> handleNotification(RemoteMessage msg) async {
  var title = msg.notification?.title ?? "Unknown title";
  var body = msg.notification?.body ?? "No body";

  Logger.info("handleNotification", 'Notification Title: ${title}');
  Logger.info("handleNotification", 'Notification Body: ${body}');

  LocalNotification.showNotification(title, body);
}
