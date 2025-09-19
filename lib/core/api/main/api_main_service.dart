// lib/core/api/api_main_service.dart
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/api_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/login/logic/login_logic.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/logout/logic/logout_logic.dart';

class ApiMainService extends ApiService {
  static final String? _baseUrl = Utils.getEnv("BASE_MAIN_URL", required: true);

  ApiMainService() : super(_baseUrl!);

  Future<Map<String, dynamic>> process({
    required String processName,
    required Map<String, dynamic> params,
    Function()? onUnauthorized,
  }) async {
    Logger.info("[ApiMainService] - process - Start, processName: $processName");
    Logger.debug("[ApiMainService] - process - Raw Params: $params");

    final sessionId = await SharedPreference.getLocalStorage("session_id");
    final sessionSecret = await SharedPreference.getLocalStorage("session_secret");
    
    Logger.debug("[ApiMainService] - process - SessionId: $sessionId, SessionSecret: $sessionSecret");

    final sortedParams = Utils.deepSortObject(params);
    Logger.debug("[ApiMainService] - process - Sorted Params: $sortedParams");

    final signature = Crypto.generateHMAC(
      jsonEncode(sortedParams),
      sessionSecret,
    );
    Logger.debug("[ApiMainService] - process - 🔑 HMAC Signature: $signature");

    final response = await post(
      "process",
      headers: {
        "session-id": sessionId ?? "",
        "signature": signature,
        "process": processName,
      },
      body: sortedParams,
    );

    Logger.info("[ApiMainService] - process - Response: $response");

    if (response["error_code"] == "401") {
      Logger.warning("[ApiMainService] - process - Unauthorized (401), calling onUnauthorized()");
    
      LogoutLogic.logout();
    }

    return response;
  }
}
