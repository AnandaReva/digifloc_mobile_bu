// lib/core/models/login_model.dart

class LoginModel {
  String usernameLogin;
  String halfNonce;
  String fullNonce;
  String challengeResponse;
  String salt;
  Map<String, dynamic> userData;
  String sessionId;
  String sessionSecret;

  LoginModel({
    this.usernameLogin = "",
    this.halfNonce = "",
    this.fullNonce = "",
    this.challengeResponse = "",
    this.salt = "",
    this.userData = const {},
    this.sessionId = "",
    this.sessionSecret = "",
  });

  factory LoginModel.fromPayload(Map<String, dynamic> payload) {
    return LoginModel(
      salt: payload['salt'] ?? "",
      fullNonce: payload['full_nonce'] ?? "",
      userData: payload['user_data'] ?? {},
      sessionId: payload['session_id'] ?? "",
      sessionSecret: payload['session_secret'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "username": usernameLogin,
      "half_nonce": halfNonce,
      "full_nonce": fullNonce,
      "challenge_response": challengeResponse,
      "salt": salt,
      "user_data": userData,
      "session_id": sessionId,
      "session_secret": sessionSecret,
    };
  }
}
