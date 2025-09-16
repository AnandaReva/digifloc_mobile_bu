/// Model untuk step 2: VerifyChallengeResponse
class VerifyChallengeResponseModel {
  String sessionId;
  String sessionSecret;
  Map<String, dynamic> userData;

  VerifyChallengeResponseModel({
    this.sessionId = "",
    this.sessionSecret = "",
    this.userData = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      "session_id": sessionId,
      "session_secret": sessionSecret,
      "user_data": userData,
    };
  }
}
