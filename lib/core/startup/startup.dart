// lib/Startup/Startup.dart

import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/firebase/firebase_message.dart';
import 'package:digifloc_mobile_service/core/repository/sso/login_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';

import 'package:intl/date_symbol_data_local.dart';

class Startup {
  // env cehck
  static bool envCheck() {
    final appKey = Utils.getEnv("APP_KEY") ?? '';
    final baseAuthUrl = Utils.getEnv("BASE_SSO_URL") ?? '';
    final baseProcessUrl = Utils.getEnv("BASE_MAIN_URL") ?? '';

    var hasMissingEnv = false;

    if (appKey.isEmpty) {
      Logger.error("[Startup] - envCheck", "❌ APP_KEY is missing.");
      hasMissingEnv = true;
    }
    if (baseAuthUrl.isEmpty) {
      Logger.error("[Startup] - envCheck", "❌ BASE_MAIN_URL is missing.");
      hasMissingEnv = true;
    }
    if (baseProcessUrl.isEmpty) {
      Logger.error("[Startup] - envCheck", "❌ BASE_PROCESS_URL is missing.");
      hasMissingEnv = true;
    }

    Logger.debug("[Startup] - envCheck", "APP_KEY: $appKey");
    Logger.debug("[Startup] - envCheck", "BASE_SSO_URL: $baseAuthUrl");
    Logger.debug("[Startup] - envCheck", "BASE_PROCESS_URL: $baseProcessUrl");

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
      Logger.debug(
        "[Startup] - sessionCheck",
        "⚠️ session_id is missing or empty.",
      );
    }
    if (!isValid(sessionSecret)) {
      Logger.debug(
        "[Startup] - sessionCheck",
        "⚠️ session_secret is missing or empty.",
      );
    }
    if (!isValid(userData)) {
      Logger.debug(
        "[Startup] - sessionCheck",
        "⚠️ user_data is missing or empty.",
      );
    }

    return isValidSession;
  }

  static Future<bool> checkFCMToken() async {
    try {
      final sessionId =
          await SharedPreference.getLocalStorage("session_id") as String?;
      if (sessionId == null || sessionId.trim().isEmpty) {
        Logger.error(
          "[Startup] - checkFCMToken",
          "❌ session_id not available, cannot sync FCM token",
        );
        return false;
      }

      final storedToken =
          await SharedPreference.getLocalStorage("fcm_token") as String?;
      Logger.debug("[Startup] - checkFCMToken", "storedToken: $storedToken");

      bool isValid(String? value) =>
          value != null && value.trim().isNotEmpty && value != "null";

      final api = ApiSsoService();
      final repo = LoginRepository(api);

      // 🔹 Jika token lama masih valid → sync ke DB
      if (isValid(storedToken)) {
        Logger.debug(
          "[Startup] - checkFCMToken",
          "📌 Token FCM from cache: $storedToken",
        );

        final response = await repo.storeFCMToken(sessionId, storedToken!);
        final errorCode = response["error_code"];
        final payload = response["payload"];

        if (errorCode == "000000" &&
            payload != null &&
            payload["status"] == "success") {
          Logger.debug(
            "[Startup] - checkFCMToken",
            "✅ FCM stored, payload: $payload",
          );
          return true;
        } else {
          Logger.error(
            "[Startup] - checkFCMToken",
            "❌ Failed to store cached FCM token: ${response["error_message"]}",
          );
          return false;
        }
      }

      // 🔹 Token belum ada → generate baru
      final fcm = FirebaseMessage();
      var (newToken, error) = await fcm.initFCM();

      if (error != null) {
        Logger.error(
          "[Startup] - checkFCMToken",
          "❌ Failed to generate FCM Token: $error",
        );
        return false;
      }

      if (newToken != null) {
        await SharedPreference.setLocalStorage("fcm_token", newToken);
        Logger.info(
          "[Startup] - checkFCMToken",
          "🔄 New FCM Token stored: $newToken",
        );

        final response = await repo.storeFCMToken(sessionId, newToken);
        final payload = response['payload'];
        final errorCode = response['error_code'];

        if (errorCode != "000000") {
          Logger.error(
            "[Startup] - checkFCMToken",
            "❌ Failed to store new FCM token: ${response["error_message"]}",
          );
          return false;
        }

        return true;
      }

      Logger.debug("[Startup] - checkFCMToken", "❌ newToken null");
      return false;
    } catch (e) {
      Logger.error(
        "[Startup] - checkFCMToken",
        "🚨 Error checkFCMToken: ${e.toString()}",
      );
      return false;
    }
  }

  static Future<String> getTimezone() async {
    try {
      var storedTimezoneDynamic = await SharedPreference.getLocalStorage(
        "timezone",
      );
      String? storedTimezone = storedTimezoneDynamic as String?;

      Logger.debug(
        "[Startup] - getTimezone",
        "storedTimezone: $storedTimezone",
      );

      bool isValid(String? value) =>
          value != null && value.trim().isNotEmpty && value != "null";

      if (isValid(storedTimezone)) {
        Logger.debug(
          "[Startup] - getTimezone",
          "📌 Timezone from cache: $storedTimezone",
        );

        // ✅ Initialize locale sesuai timezone
        await _initLocaleFromTimezone(storedTimezone!);
        return storedTimezone;
      }

      // Timezone belum ada → generate baru
      DateTime now = DateTime.now();
      String timeZoneName = now.timeZoneName;

      await SharedPreference.setLocalStorage("timezone", timeZoneName);
      Logger.info(
        "[Startup] - getTimezone",
        "🔄 New Timezone stored: $timeZoneName",
      );

      // ✅ Initialize locale sesuai timezone
      await _initLocaleFromTimezone(timeZoneName);

      return timeZoneName;
    } catch (e) {
      Logger.error(
        "[Startup] - getTimezone",
        "❌ Error getTimezone: ${e.toString()}",
      );

      // fallback ke default dari AppConstants
      return AppConstants.defaultTimezone;
    }
  }

  /// Helper: pilih locale berdasarkan timezone
  static Future<void> _initLocaleFromTimezone(String timeZone) async {
    // Default ke English
    String locale = "en_US";

    if (timeZone.contains("Jakarta")) {
      locale = "id_ID";
    } else if (timeZone.contains("Singapore") ||
        timeZone.contains("Kuala_Lumpur")) {
      locale = "ms_MY";
    } else if (timeZone.contains("Tokyo")) {
      locale = "ja_JP";
    }

    Logger.info(
      "[Startup] - _initLocaleFromTimezone",
      "🌍 Initializing locale: $locale for TZ: $timeZone",
    );

    await initializeDateFormatting(locale, null);
  }

  /* @hunterkiller
    exp call : 
    Startup.sessionCheck();
   */
}
