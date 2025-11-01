// lib/features/sso/presentation/logic/login_logic.dart
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/firebase/firebase_message.dart';
import 'package:digifloc_mobile_service/core/startup/startup.dart';
import 'package:digifloc_mobile_service/core/repository/sso/login_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/login_model.dart';
import 'package:digifloc_mobile_service/features/sso/model/verify_challenge_response_model.dart';
import 'package:flutter/material.dart';

class LoginLogic with ChangeNotifier {
  final className = "[LoginLogic]";

  // ================= State =================
  final LoginModel _model = LoginModel();
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String _usernameError = '';
  String _passwordError = '';

  final PopupInfoLogic popupInfoLogic;

  // ================= Callbacks =================
  final Function() onNavigateToPondList;
  final Function() onNavigateToOnBoarding;
  final Function() onNavigateToResetPassword;

  LoginLogic({
    required this.popupInfoLogic,
    required this.onNavigateToPondList,
    required this.onNavigateToOnBoarding,
    required this.onNavigateToResetPassword,
  });

  // ================= Getters =================
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  String get usernameError => _usernameError;
  String get passwordError => _passwordError;
  LoginModel get model => _model;

  // ================= UI Logic =================
  void usernameRules(String usernameInput) {
    Logger.debug("$className- usernameRules", "START - input='$usernameInput'");

    _model.usernameLogin = usernameInput.trim();
    Logger.debug(
      "$className- usernameRules",
      "STATE CHANGE - usernameLogin='${_model.usernameLogin}'",
    );

    if (_model.usernameLogin.isEmpty) {
      _usernameError = "Username tidak boleh kosong";
    } else if (_model.usernameLogin.length < 2) {
      _usernameError = "Username minimal 2 karakter";
    } else {
      _usernameError = '';
    }
    Logger.debug(
      "$className- usernameRules",
      "STATE CHANGE - usernameError='$_usernameError'",
    );

    notifyListeners();
    Logger.debug("$className- usernameRules", "END");
  }

  void passwordRules(String passwordInput) {
    Logger.debug(
      "$className- passwordRules",
      "START - input length=${passwordInput.length}",
    );

    if (passwordInput.isEmpty) {
      _passwordError = "Password tidak boleh kosong";
    } else if (passwordInput.length < 8) {
      _passwordError = "Password minimal 8 karakter";
    } else {
      _passwordError = '';
    }
    Logger.debug(
      "$className- passwordRules",
      "STATE CHANGE - passwordError='$_passwordError'",
    );

    notifyListeners();
    Logger.debug("$className- passwordRules", "END");
  }

  bool get isLoginButtonEnabled {
    final enabled =
        _model.usernameLogin.trim().isNotEmpty &&
        _usernameError.isEmpty &&
        _passwordError.isEmpty;

    Logger.debug(
      "$className- isLoginButtonEnabled",
      "CALCULATED - enabled=$enabled",
    );
    return enabled;
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    Logger.debug(
      "$className- togglePasswordVisibility",
      "STATE CHANGE - isPasswordVisible=$_isPasswordVisible",
    );
    notifyListeners();
  }

  // ================ Helper =================
  void _setLoading(bool loading) {
    _isLoading = loading;
    Logger.debug(
      "$className- _setLoading",
      "STATE CHANGE - isLoading=$_isLoading",
    );
    notifyListeners();
  }

  void _showPopup(String status, String title, String message) {
    Logger.info("$className- _showPopup", "Popup [$status] - $title: $message");
    popupInfoLogic.show(
      status: status, // "success" | "error" | "info"
      title: title,
      message: message,
    );
  }

  // ================= Business Logic =================
  Future<void> submitLogin(String username, String password) async {
    Logger.debug(
      "$className- submitLogin",
      "START - username='$username', password length=${password.length}",
    );

    _model.usernameLogin = username.trim();
    Logger.debug(
      "$className- submitLogin",
      "STATE CHANGE - usernameLogin='${_model.usernameLogin}'",
    );
    _setLoading(true);

    if (_model.usernameLogin.isEmpty || password.isEmpty) {
      Logger.warning(
        "$className- submitLogin",
        "VALIDATION FAILED - username or password empty",
      );
      _setLoading(false);
      _showPopup(
        "error",
        "Login Gagal",
        "Username dan password tidak boleh kosong",
      );
      return;
    }

    _model.halfNonce = Utils.randomString(8);
    Logger.debug(
      "$className- submitLogin",
      "STATE CHANGE - halfNonce='${_model.halfNonce}'",
    );

    try {
      await doLogin();
      await doVerify(password);
      Logger.info("$className- submitLogin", "SUCCESS - Navigate to Pond List");
      onNavigateToPondList();
    } catch (e) {
      Logger.error("$className- submitLogin", "EXCEPTION - $e");
    } finally {
      _setLoading(false);
      Logger.debug("$className- submitLogin", "END");
    }
  }

  /// Step 1: Login (ambil salt + fullNonce)
  Future<void> doLogin() async {
    Logger.debug(
      "$className- doLogin",
      "START - username='${_model.usernameLogin}', halfNonce='${_model.halfNonce}'",
    );

    final api = ApiSsoService();
    final repo = LoginRepository(api);

    final response = await repo.login(_model.usernameLogin, _model.halfNonce);
    Logger.debug("$className- doLogin", "RESPONSE - $response");

    final errorCode = response['error_code'];
    final payload = response['payload'] is Map
        ? Map<String, dynamic>.from(response['payload'])
        : {};

    Logger.debug(
      "$className- doLogin",
      "PARSED - errorCode=$errorCode, payload=$payload",
    );

    if (errorCode != "000") {
      String message;
      if (errorCode == "401") {
        message = "Username atau password salah";
      } else if (errorCode == "403") {
        message = "Password salah";
      } else if (errorCode == "429") {
        final remaining = payload['remaining_time'] ?? 60;
        message = "Coba lagi dalam $remaining detik";
      } else {
        message = "Terjadi kesalahan (kode: $errorCode)";
      }

      Logger.error("$className- doLogin", "FAILED - $message");
      _showPopup("error", "Login Gagal", message);
      throw Exception("Login gagal dengan kode: $errorCode");
    }

    _model.fullNonce = payload['full_nonce']?.toString() ?? "";
    _model.salt = payload['salt']?.toString() ?? "";
    Logger.debug(
      "$className- doLogin",
      "STATE CHANGE - fullNonce='${_model.fullNonce}', salt='${_model.salt}'",
    );

    Logger.debug("$className- doLogin", "END");
  }

  Future<void> doVerify(String password) async {
    Logger.debug(
      "$className- doVerify",
      "START - password length=${password.length}",
    );

    try {
      final api = ApiSsoService();
      final repo = LoginRepository(api);

      final challengeResponse = _calculateChallengeResponse(password);
      Logger.debug(
        "$className- doVerify",
        "CALCULATED - challengeResponse='$challengeResponse'",
      );

      final verifyResp = await repo.verifyChallengeResponse(
        challengeResponse ?? "",
        _model.fullNonce,
      );
      Logger.debug("$className- doVerify", "RESPONSE - $verifyResp");

      final errorCode = verifyResp['error_code'];
      final payload = verifyResp['payload'] is Map
          ? Map<String, dynamic>.from(verifyResp['payload'])
          : {};
      Logger.debug(
        "$className- doVerify",
        "PARSED - errorCode=$errorCode, payload=$payload",
      );

      if (errorCode != "000") {
        String message;
        if (errorCode == "401") {
          message = "Username atau password salah";
        } else if (errorCode == "403") {
          message = "Password salah";
        } else {
          message = "Verifikasi gagal (kode: $errorCode)";
        }

        Logger.error("$className- doVerify", "FAILED - $message");
        _showPopup("error", "Login Gagal", message);
        throw Exception("Verifikasi gagal dengan kode: $errorCode");
      }

      final verifyModel = VerifyChallengeResponseModel(
        sessionId: payload['session_id']?.toString() ?? "",
        sessionSecret: payload['session_secret']?.toString() ?? "",
        userData: (payload['user_data'] is Map)
            ? Map<String, dynamic>.from(payload['user_data'] as Map)
            : {},
      );
      Logger.debug(
        "$className- doVerify",
        "STATE CHANGE - verifyModel=$verifyModel",
      );

      SharedPreference.setLocalStorage("user_data", verifyModel.userData);
      SharedPreference.setLocalStorage("session_id", verifyModel.sessionId);
      SharedPreference.setLocalStorage(
        "session_secret",
        verifyModel.sessionSecret,
      );
      Logger.info(
        "$className- doVerify",
        "SESSION STORED - sessionId=${verifyModel.sessionId}",
      );

      // Setelah login berhasil, simpan FCM token
      // await _storeFCMToken(verifyModel.sessionId);
      Logger.info("$className- Checking FCM token after login");
      await Startup.checkFCMToken();

      // bool
    } catch (e) {
      Logger.error("$className- doVerify", "EXCEPTION - $e");
      throw Exception("Terjadi kesalahan saat verifikasi: $e");
    }

    Logger.debug("$className- doVerify", "END");
  }

  // Future<void> _storeFCMToken(String sessionId) async {
  //   Logger.debug("$className- _storeFCMToken", "START");
  //   try {
  //     final fcm = FirebaseMessage();
  //     var (newToken, error) = await fcm.initFCM();

  //     if (error != null) {
  //       Logger.error(
  //         "$className- _storeFCMToken",
  //         "❌ Failed to generate FCM Token: $error",
  //       );
  //       return;
  //     }

  //     if (newToken != null) {
  //       await SharedPreference.setLocalStorage("fcm_token", newToken);
  //       Logger.info(
  //         "$className- _storeFCMToken",
  //         "🔄 New FCM Token stored: $newToken",
  //       );

  //       final api = ApiSsoService();
  //       final repo = LoginRepository(api);
  //       final response = await repo.storeFCMToken(sessionId, newToken);
  //       final payload = response['payload'];
  //       final errorCode = response['error_code'];

  //       if (errorCode != "000") {
  //         Logger.error(
  //           "$className- _storeFCMToken",
  //           "❌ Failed to store new FCM token: ${response["error_message"]}",
  //         );
  //       } else {
  //         Logger.info(
  //           "$className- _storeFCMToken",
  //           "✅ FCM token successfully stored to DB.",
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     Logger.error(
  //       "$className- _storeFCMToken",
  //       "🚨 Exception: ${e.toString()}",
  //     );
  //   }
  //   Logger.debug("$className- _storeFCMToken", "END");
  // }

  String? _calculateChallengeResponse(String password) {
    Logger.debug(
      "$className- _calculateChallengeResponse",
      "START - salt='${_model.salt}', fullNonce='${_model.fullNonce}'",
    );

    if (_model.salt.isEmpty || _model.fullNonce.isEmpty) {
      Logger.warning(
        "$className- _calculateChallengeResponse",
        "MISSING DATA - salt or fullNonce kosong",
      );
      return null;
    }

    final saltedPassword = Crypto.generateHMAC(password, _model.salt);
    final response = Crypto.generateHMAC(_model.fullNonce, saltedPassword);

    Logger.debug(
      "$className- _calculateChallengeResponse",
      "CALCULATED - saltedPassword='$saltedPassword', response='$response'",
    );
    Logger.debug("$className- _calculateChallengeResponse", "END");

    return response;
  }

  // ================= Navigation =================
  void toOnBoarding() {
    Logger.info("$className- Navigation", "toOnBoarding()");
    onNavigateToOnBoarding();
  }

  void toResetPassword() {
    Logger.info("$className- Navigation", "toResetPassword()");
    onNavigateToResetPassword();
  }

  void toPondList() {
    Logger.info("$className- Navigation", "toPondList()");
    onNavigateToPondList();
  }
}
