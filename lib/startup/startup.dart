// lib/startup/startup.dart

import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';

class StartUp {
  // env cehck
  static bool envCheck() {
    final appKey = Utils.getEnv("APP_KEY") ?? '';
    final baseAuthUrl = Utils.getEnv("BASE_AUTH_URL") ?? '';
    final baseProcessUrl = Utils.getEnv("BASE_MAIN_URL") ?? '';

    var hasMissingEnv = false;

    if (appKey.isEmpty) {
      Logger.error("StartUp", "❌ APP_KEY is missing.");
      hasMissingEnv = true;
    }
    if (baseAuthUrl.isEmpty) {
      Logger.error("StartUp", "❌ BASE_AUTH_URL is missing.");
      hasMissingEnv = true;
    }
    if (baseProcessUrl.isEmpty) {
      Logger.error("StartUp", "❌ BASE_PROCESS_URL is missing.");
      hasMissingEnv = true;
    }

    Logger.debug("StartUp", "APP_KEY: $appKey");
    Logger.debug("StartUp", "BASE_AUTH_URL: $baseAuthUrl");
    Logger.debug("StartUp", "BASE_PROCESS_URL: $baseProcessUrl");

    return !hasMissingEnv;
  }

  // session check
  static Future<bool> sessionCheck() async {
    final sessionId = await SharedPreference.getLocalStorage("session_id");
    final sessionSecret = await SharedPreference.getLocalStorage(
      "session_secret",
    );
    final userData = await SharedPreference.getLocalStorage("user_data");

    bool isValid(String? value) =>
        value != null && value.trim().isNotEmpty && value != "null";

    final isValidSession =
        isValid(sessionId) && isValid(sessionSecret) && isValid(userData);

    if (!isValid(sessionId)) {
      Logger.warning("StartUp", "⚠️ session_id is missing or empty.");
    }
    if (!isValid(sessionSecret)) {
      Logger.warning("StartUp", "⚠️ session_secret is missing or empty.");
    }
    if (!isValid(userData)) {
      Logger.warning("StartUp", "⚠️ user_data is missing or empty.");
    }

    return isValidSession;
  }

  /* @hunterkiller
    exp call : 
    StartUp.sessionCheck();
   */
}
