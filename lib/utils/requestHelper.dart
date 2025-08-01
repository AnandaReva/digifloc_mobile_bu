// lib/utils/requestHelper.dart
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:digifloc_mobile_service/crypto/crypto.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:http/http.dart' as http;
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:digifloc_mobile_service/components/auth/logout.dart';

class RequestHelper {
  // Retrieve BASE_AUTH_URL from environment
  static String? getBaseAuthURL() {
    final baseUrl = Utils.getEnv("BASE_AUTH_URL", required: true);
    Logger.debug("RequestHelper.getBaseAuthURL", "BaseAuthURL: $baseUrl");
    return baseUrl;
  }

  // Retrieve BASE_PROCESS_URL from environment
  static String? getBaseMainURL() {
    final baseUrl = Utils.getEnv("BASE_MAIN_URL", required: true);
    Logger.debug("RequestHelper.getBaseMainURL", "BaseProcessURL: $baseUrl");
    return baseUrl;
  }

  static Future<Map<String, dynamic>> authProcess({
    required String processName,
    Map<String, dynamic> params = const {},
  }) async {
    final baseUrl = getBaseAuthURL();
    final fullUrl = "${baseUrl?.replaceAll(RegExp(r'/+$'), '')}/process";

    Logger.debug("AuthProcess", "fu;;Url: $fullUrl ");

    final sortedParams = Utils.deepSortObject(params);
    Logger.debug("AuthProcess", "🔄 Parameters (sorted): $sortedParams");

    final bodyString = jsonEncode(sortedParams);
    Logger.debug("AuthProcess", "🔒 Encrypted String: $bodyString");

    final appKey = Utils.getEnv("APP_KEY");
    if (appKey == null) {
      throw Exception("APP_KEY is missing in environment variables.");
    }

    // 🔐 Encrypt the sorted parameter string
    final encryptedSignature = Crypto.encryptAES256(bodyString, appKey);
    Logger.debug("AuthProcess", "📩 Signature: $encryptedSignature");

    try {
      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {
          "Content-Type": "application/json",
          "signature": ?encryptedSignature,
          "process": processName,
        },
        body: bodyString,
      );

      final data = jsonDecode(response.body);
      Logger.debug("AuthProcess", "✅ Response: $data");

      final errorCode = (data["error_code"] ?? "999999").toString().substring(
        0,
        3,
      );
      final errorMessage = data["error_message"] ?? "Unknown error";
      final payload = data["payload"] ?? {};

      return errorCode == "000"
          ? {
              "error_code": "000",
              "error_message": "",
              "payload": payload,
              "status": "success",
            }
          : {
              "error_code": errorCode,
              "error_message": errorMessage,
              "payload": payload,
              "status": "error",
            };
    } catch (error) {
      Logger.error("AuthProcess", "🚨 Request error: $error");
      return {
        "error_code": "999999",
        "error_message": error.toString(),
        "payload": {},
        "status": "error",
      };
    }
  }

  /// Send authenticated HMAC request to backend `/process` endpoint
  static Future<Map<String, dynamic>> mainProcess({
    required String processName,
    required Map<String, dynamic> params,

    Function()? onUnauthorized,
  }) async {
    final baseUrl = getBaseMainURL();
    final fullUrl = "${baseUrl?.replaceAll(RegExp(r'/+$'), '')}/process";

    var sessionId = await SharedPreference.getLocalStorage("session_id");
    var sessionSecret = await SharedPreference.getLocalStorage("session_secret");

    Logger.info("Process", "📡 Request to: $fullUrl");
    final sortedParams = Utils.deepSortObject(params);
    Logger.debug("Process", "🔄 Parameters (sorted): $sortedParams");

    final bodyString = jsonEncode(sortedParams);
    final hmacKey = utf8.encode(await sessionSecret);
    final hmacMessage = utf8.encode(bodyString);
    final hmac = Hmac(sha256, hmacKey);
    final signature = hmac.convert(hmacMessage).toString();

    Logger.debug("Process", "🔏 HMAC message: $bodyString");
    Logger.debug("Process", "🔑 HMAC key: $sessionSecret");
    Logger.debug("Process", "🧾 Signature: $signature");

    try {
      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {
          "Content-Type": "application/json",
          "session_id": sessionId,
          "signature": signature,
          "process": processName,
        },
        body: bodyString,
      );

      final data = jsonDecode(response.body);
      Logger.debug("Process", "✅ Response: $data");

      final errorCode = data["error_code"] ?? "999999";
      final errorMessage = data["error_message"] ?? "Unknown error";
      final payload = data["payload"] ?? {};

      if (errorCode == "401") {
        Logger.warning(
          "Process",
          "⚠️ Unauthorized. Triggering logout procedure...",
        );
        onUnauthorized?.call();

        // Logout procedure:
        // 1. Remove user_data, session_id, and session_secret from storage
        // 2. Clear global variables
        // 3. Force navigation to login screen

        await LogoutLogic.execute();
      }

      return {
        "error_code": errorCode,
        "error_message": errorCode == "000000" ? "" : errorMessage,
        "payload": payload,
        "status": errorCode == "000000" ? "success" : "error",
      };
    } catch (error) {
      Logger.error("Process", "🚨 Request error: $error");
      return {
        "error_code": "999999",
        "error_message": error.toString(),
        "payload": {},
        "status": "error",
      };
    }
  }
}


/* 
  @hunteKiller
   call exp : 

    final response = await RequestHelper.authProcess(
        processName: "login",
        params: {"username": username, "half_nonce": halfNonce},
      );


 */