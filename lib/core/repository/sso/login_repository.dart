// lib/core/repository/sso/login_repository.dart


import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';

class Loginrepository {
  final ApiSsoService api;

  Loginrepository(this.api);

  Future<Map<String, dynamic>> login(String username, String halfNonce) async {
    return await api.process(
      processName: "login",
      params: {
        "username": username,
        "half_nonce": halfNonce,
      },
    );
  }
  Future<Map<String, dynamic>> verifyChallengeResponse(String challengeResponse, String halfNonce) async {
    return await api.process(
      processName: "verify_challenge_response",
      params: {
        "challenge_response": challengeResponse,
        "full_nonce": halfNonce,
      },
    );
  }


    Future<Map<String, dynamic>> storeFCMToken(String sessionId, String token) async {
    return await api.process(
      processName: "store_fcm_token_data",
      params: {
        "token": token,
        "session_id": sessionId,
      },
    );
  }



}
