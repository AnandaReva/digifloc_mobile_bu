import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/crypto/crypto.dart";
import "package:digifloc_mobile_service/utils/utils.dart";
import "package:digifloc_mobile_service/utils/sharedfPreference.dart";
import "package:digifloc_mobile_service/utils/requestHelper.dart";

class LoginLogic {
  // ========================== Private State ==========================
  String _usernameLogin = "";
  String _halfNonce = "";
  String _fullNonce = "";
  String _challengeResponse = "";
  String _salt = "";

  Map<String, dynamic> _userData = {};
  String _sessionId = "";
  String _sessionSecret = "";


  // ===================== Public Methods ====================
  Future<void> submitLogin(String username, String password) async {
    _usernameLogin = username.trim();
    if (_usernameLogin.isEmpty || password.isEmpty) {
      Logger.error("submitLogin", "Username or password is empty");
      throw Exception("Username atau password tidak boleh kosong");
    }

    _halfNonce = Utils.randomString(8);
    Logger.debug("submitLogin", "Generated halfNonce: $_halfNonce");

    bool loginOk = await _login(_usernameLogin, _halfNonce);
    if (!loginOk) {
      Logger.error("submitLogin", "Failed to initiate login");
      throw Exception("Gagal memulai proses login");
    }

    _challengeResponse = _calculateChallengeResponse(password)!;

    bool verifyOk = await _verifyChallengeResponse(
      _fullNonce,
      _challengeResponse,
    );
    if (!verifyOk) {
      Logger.error("submitLogin", "Challenge Resposne verification failed");
      throw Exception("Verifikasi login gagal");
    }

    Logger.info("submitLogin", "Login successful");

    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  void toResetPasswordPage() {
    Logger.debug("LoginLogic", "Navigating to Reset Password screen");
    GlobalVar.router?.go("/reset-password");
  }

  // ===================== Private Methods =======================
  Future<bool> _login(String username, String halfNonce) async {
    try {
      final response = await RequestHelper.authProcess(
        processName: "login",
        params: {"username": username, "half_nonce": halfNonce},
      );

      // Expected response format:
      // payload: {
      //   "salt": String,
      //   "full_nonce": String
      // }

      final responseBE = response['payload'];
      Logger.debug("_login", "login response: $responseBE");

      _salt = responseBE['salt'];
      _fullNonce = responseBE['full_nonce'];

      Logger.debug("_login", "Received salt and full_nonce from server");
      return true;
    } catch (e) {
      Logger.error("_login", "Login error: $e");
      return false;
    }
  }

  Future<bool> _verifyChallengeResponse(
    String fullNonceParam,
    String challengeResponseParam,
  ) async {
    try {
      final response = await RequestHelper.authProcess(
        processName: "verify_challenge_response",
        params: {
          "full_nonce": fullNonceParam,
          "challenge_response": challengeResponseParam,
        },
      );

      // Expected response format:
      // payload: {
      //   "user_data": {
      //     "username": "",
      //     "email": "",
      //     ...
      //   },
      //   "session_id": String,
      //   "session_secret": String
      // }

      final responseBE = response['payload'];
      Logger.debug(
        "_verifyChallengeResponse",
        "_verify Challenge Response: $responseBE",
      );

      _userData = responseBE['user_data'];
      _sessionId = responseBE['session_id'];
      _sessionSecret = responseBE['session_secret'];
   

      // Save to persistent storage
      await SharedPreference.setLocalStorage("user_data", _userData);
      await SharedPreference.setLocalStorage("session_id", _sessionId);
      await SharedPreference.setLocalStorage("session_secret", _sessionSecret);

      await SharedPreference.setLocalStorage("user_data", _userData);


      return true;
    } catch (e) {
      Logger.error("_verifyChallengeResponse", "Verify challenge response error: $e");
      return false;
    }
  }

  String? _calculateChallengeResponse(String password) {
    // Generate salted password using HMAC
    final saltedPassword = Crypto.generateHMAC(password, _salt);

    // Generate challenge response
    final response = Crypto.generateHMAC(_fullNonce, saltedPassword);
    Logger.debug(
      "_calculateChallengeResponse",
      "Challenge response calculated",
    );
    return response;
  }
}