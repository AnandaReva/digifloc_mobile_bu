// lib/startup/startup.dart

import 'package:digifloc_mobile_service/business/notification/localNotification.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:intl/date_symbol_data_local.dart';

class StartUp {
  // env cehck
  static bool envCheck() {
    final appKey = Utils.getEnv("APP_KEY") ?? '';
    final baseAuthUrl = Utils.getEnv("BASE_SSO_URL") ?? '';
    final baseProcessUrl = Utils.getEnv("BASE_MAIN_URL") ?? '';

    var hasMissingEnv = false;

    if (appKey.isEmpty) {
      Logger.error("StartUp", "❌ APP_KEY is missing.");
      hasMissingEnv = true;
    }
    if (baseAuthUrl.isEmpty) {
      Logger.error("StartUp", "❌ BASE_MAIN_URL is missing.");
      hasMissingEnv = true;
    }
    if (baseProcessUrl.isEmpty) {
      Logger.error("StartUp", "❌ BASE_PROCESS_URL is missing.");
      hasMissingEnv = true;
    }

    Logger.debug("StartUp", "APP_KEY: $appKey");
    Logger.debug("StartUp", "BASE_SSO_URL: $baseAuthUrl");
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

  static Future<bool> checkFCMToken() async {
    try {
      var storedTokenDynamic = await SharedPreference.getLocalStorage(
        "fcm_token",
      );
      String? storedToken = storedTokenDynamic as String?;

      Logger.debug("StartUp", "storedToken: $storedToken");

      bool isValid(String? value) =>
          value != null && value.trim().isNotEmpty && value != "null";

      final sessionId =
          await SharedPreference.getLocalStorage("session_id") as String?;
      if (!isValid(sessionId)) {
        Logger.error(
          "StartUp",
          "❌ session_id not available, cannot sync FCM token",
        );
        return false;
      }

      if (isValid(storedToken)) {
        Logger.debug("StartUp", "📌 Token FCM from cache: $storedToken");

        final isStoredToken = await storeFCMTokenToDB(sessionId!, storedToken!);
        if (!isStoredToken) {
          Logger.error("StartUp", "❌ Gagal menyimpan token FCM ke DB.");
          return false;
        }

        Logger.debug("StartUp", 'Token valid');
        return true;
      }

      // Token belum ada → generate baru
      final fcm = FirebaseMessage();
      var (newToken, error) = await fcm.initFCM();

      if (error != null) {
        Logger.error("StartUp", "❌ Gagal generate FCM Token: $error");
        return false;
      }

      if (newToken != null) {
        await SharedPreference.setLocalStorage("fcm_token", newToken);
        Logger.info("StartUp", "🔄 New FCM Token stored: $newToken");

        final isStoredToken = await storeFCMTokenToDB(sessionId!, newToken);
        if (!isStoredToken) {
          Logger.error("StartUp", "❌ Gagal simpan token FCM baru ke DB.");
          return false;
        }

        return true;
      }

      Logger.warning("StartUP", "newToken null");
      return false;
    } catch (e) {
      Logger.error("StartUp", "❌ Error checkFCMToken: ${e.toString()}");
      return false;
    }
  }

  static Future<bool> storeFCMTokenToDB(String sessionId, String token) async {
    try {
      final params = {"session_id": sessionId, "token": token};

      final response = await RequestHelper.authProcess(
        processName: "store_fcm_token_data",
        params: params,
      );

      Logger.debug("storeFCMTokenToDB", "params: $params");

      final payload = response['payload'];
      Logger.debug(
        "storeFCMTokenToDB",
        "store_fcm_token_data payload: $payload",
      );

      if (payload == null || payload["status"] != "success") {
        throw Exception("Failed to store FCM token: status != success");
      }

      Logger.debug("storeFCMTokenToDB", "success");
      return true;
    } catch (e, stack) {
      Logger.error("storeFCMTokenToDB", "error: $e\n$stack");
      return false;
    }
  }

  static Future<void> getTimezone() async {
    try {
      var storedTimezoneDynamic = await SharedPreference.getLocalStorage(
        "timezone",
      );
      String? storedTimezone = storedTimezoneDynamic as String?;

      Logger.debug("StartUp", "storedTimezone: $storedTimezone");

      bool isValid(String? value) =>
          value != null && value.trim().isNotEmpty && value != "null";

      if (isValid(storedTimezone)) {
        Logger.debug("StartUp", "📌 Timezone from cache: $storedTimezone");
        GlobalVar.timeZone = storedTimezone!;

        // ✅ Initialize locale sesuai timezone
        await _initLocaleFromTimezone(GlobalVar.timeZone);
        return;
      }

      // Timezone belum ada → generate baru
      DateTime now = DateTime.now();
      String timeZoneName = now.timeZoneName;
      GlobalVar.timeZone = timeZoneName;

      await SharedPreference.setLocalStorage("timezone", timeZoneName);
      Logger.info("StartUp", "🔄 New Timezone stored: $timeZoneName");

      // ✅ Initialize locale sesuai timezone
      await _initLocaleFromTimezone(GlobalVar.timeZone);

      return;
    } catch (e) {
      Logger.error("StartUp", "❌ Error getTimezone: ${e.toString()}");
      return;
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

    Logger.info("StartUp", "🌍 Initializing locale: $locale for TZ: $timeZone");

    await initializeDateFormatting(locale, null);
  }

  /* @hunterkiller
    exp call : 
    StartUp.sessionCheck();
   */
}
