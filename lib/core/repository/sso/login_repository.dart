// lib/core/repository/sso/login_repository.dart

import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

class LoginRepository {
  final ApiSsoService api;

  LoginRepository(this.api);

  Future<Map<String, dynamic>> login(String username, String halfNonce) async {
    Logger.debug("[LoginRepository] - login", "START");
    Logger.debug(
      "[LoginRepository] - login", 
      "Parameters - username: '$username' (type: ${username.runtimeType}), halfNonce: '$halfNonce' (type: ${halfNonce.runtimeType})"
    );

    try {
      final result = await api.process(
        processName: "login",
        params: {
          "username": username,
          "half_nonce": halfNonce,
        },
      );

      Logger.debug(
        "[LoginRepository] - login", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[LoginRepository] - login", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[LoginRepository] - login", "Exception: $e");
      Logger.error("[LoginRepository] - login", "Stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyChallengeResponse(String challengeResponse, String halfNonce) async {
    Logger.debug("[LoginRepository] - verifyChallengeResponse", "START");
    Logger.debug(
      "[LoginRepository] - verifyChallengeResponse", 
      "Parameters - challengeResponse: [REDACTED] (type: ${challengeResponse.runtimeType}), halfNonce: '$halfNonce' (type: ${halfNonce.runtimeType})"
    );

    try {
      final result = await api.process(
        processName: "verify_challenge_response",
        params: {
          "challenge_response": challengeResponse,
          "full_nonce": halfNonce,
        },
      );

      Logger.debug(
        "[LoginRepository] - verifyChallengeResponse", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[LoginRepository] - verifyChallengeResponse", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[LoginRepository] - verifyChallengeResponse", "Exception: $e");
      Logger.error("[LoginRepository] - verifyChallengeResponse", "Stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> storeFCMToken(String sessionId, String token) async {
    Logger.debug("[LoginRepository] - storeFCMToken", "START");
    Logger.debug(
      "[LoginRepository] - storeFCMToken", 
      "Parameters - sessionId: '$sessionId' (type: ${sessionId.runtimeType}), token: '$token' (type: ${token.runtimeType})"
    );

    try {
      final result = await api.process(
        processName: "store_fcm_token_data",
        params: {
          "token": token,
          "session_id": sessionId,
        },
      );

      Logger.debug(
        "[LoginRepository] - storeFCMToken", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[LoginRepository] - storeFCMToken", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[LoginRepository] - storeFCMToken", "Exception: $e");
      Logger.error("[LoginRepository] - storeFCMToken", "Stack trace: $stackTrace");
      rethrow;
    }
  }
}