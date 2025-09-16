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
      Logger.error("[Startup]", "❌ APP_KEY is missing.");
      hasMissingEnv = true;
    }
    if (baseAuthUrl.isEmpty) {
      Logger.error("[Startup]", "❌ BASE_MAIN_URL is missing.");
      hasMissingEnv = true;
    }
    if (baseProcessUrl.isEmpty) {
      Logger.error("[Startup]", "❌ BASE_PROCESS_URL is missing.");
      hasMissingEnv = true;
    }

    Logger.debug("[Startup]", "APP_KEY: $appKey");
    Logger.debug("[Startup]", "BASE_SSO_URL: $baseAuthUrl");
    Logger.debug("[Startup]", "BASE_PROCESS_URL: $baseProcessUrl");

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
      Logger.debug("[Startup]", "⚠️ session_id is missing or empty.");
    }
    if (!isValid(sessionSecret)) {
      Logger.debug("[Startup]", "⚠️ session_secret is missing or empty.");
    }
    if (!isValid(userData)) {
      Logger.debug("[Startup]", "⚠️ user_data is missing or empty.");
    }

    return isValidSession;
  }

  static Future<bool> checkFCMToken() async {
    try {
      final sessionId =
          await SharedPreference.getLocalStorage("session_id") as String?;
      if (sessionId == null || sessionId.trim().isEmpty) {
        Logger.error(
          "Startup",
          "❌ session_id not available, cannot sync FCM token",
        );
        return false;
      }

      final storedToken =
          await SharedPreference.getLocalStorage("fcm_token") as String?;
      Logger.debug("[Startup]", "storedToken: $storedToken");

      bool isValid(String? value) =>
          value != null && value.trim().isNotEmpty && value != "null";

      final api = ApiSsoService();
      final repo = LoginRepository(api);

      // 🔹 Jika token lama masih valid → sync ke DB
      if (isValid(storedToken)) {
        Logger.debug("[Startup]", "📌 Token FCM from cache: $storedToken");

        final response = await repo.storeFCMToken(sessionId, storedToken!);
        if (response["success"] == true) {
          Logger.debug("[Startup]","✅ FCM stored, payload: ${response["payload"]}",);
          return true;
        } else {
          Logger.error("[Startup]","❌ Failed to store cached FCM token: ${response["error_message"]}",);
          return false;
        }
      }

      // 🔹 Token belum ada → generate baru
      final fcm = FirebaseMessage();
      var (newToken, error) = await fcm.initFCM();

      if (error != null) {
        Logger.error("[Startup]", "❌ Failed to generate FCM Token: $error");
        return false;
      }

      if (newToken != null) {
        await SharedPreference.setLocalStorage("fcm_token", newToken);
        Logger.info("[Startup]", "🔄 New FCM Token stored: $newToken");

        final response = await repo.storeFCMToken(sessionId, newToken);
        if (response["success"] == true) {
          Logger.debug("[Startup]","✅ New FCM stored, payload: ${response["payload"]}");
          return true;
        } else {
          Logger.error(
            "Startup",
            "❌ Failed to store new FCM token: ${response["error_message"]}",
          );
          return false;
        }
      }

      Logger.debug("[Startup]", "❌ newToken null");
      return false;
    } catch (e) {
      Logger.error("[Startup]", "🚨 Error checkFCMToken: ${e.toString()}");
      return false;
    }
  }

  static Future<String> getTimezone() async {
    try {
      var storedTimezoneDynamic = await SharedPreference.getLocalStorage(
        "timezone",
      );
      String? storedTimezone = storedTimezoneDynamic as String?;

      Logger.debug("[Startup]", "storedTimezone: $storedTimezone");

      bool isValid(String? value) =>
          value != null && value.trim().isNotEmpty && value != "null";

      if (isValid(storedTimezone)) {
        Logger.debug("[Startup]", "📌 Timezone from cache: $storedTimezone");

        // ✅ Initialize locale sesuai timezone
        await _initLocaleFromTimezone(storedTimezone!);
        return storedTimezone;
      }

      // Timezone belum ada → generate baru
      DateTime now = DateTime.now();
      String timeZoneName = now.timeZoneName;

      await SharedPreference.setLocalStorage("timezone", timeZoneName);
      Logger.info("[Startup]", "🔄 New Timezone stored: $timeZoneName");

      // ✅ Initialize locale sesuai timezone
      await _initLocaleFromTimezone(timeZoneName);

      return timeZoneName;
    } catch (e) {
      Logger.error("[Startup]", "❌ Error getTimezone: ${e.toString()}");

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

    Logger.info("[Startup]", "🌍 Initializing locale: $locale for TZ: $timeZone");

    await initializeDateFormatting(locale, null);
  }

  /* @hunterkiller
    exp call : 
    Startup.sessionCheck();
   */
}
