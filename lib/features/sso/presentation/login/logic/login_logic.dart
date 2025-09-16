// lib/features/sso/presentation/logic/login_logic.dart
import 'dart:ffi';

import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/repository/sso/login_repository.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/login_model.dart';
import 'package:digifloc_mobile_service/features/sso/model/verify_challenge_response_model.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class LoginLogic with ChangeNotifier {
  // ================= State =================
  LoginModel _model = LoginModel();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  // Validation
  String _usernameError = '';
  String _passwordError = '';

  // ================= Getters =================
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  String get usernameError => _usernameError;
  String get passwordError => _passwordError;

  LoginModel get model => _model;

  // ================= UI Logic =================
  void usernameRules(String usernameInput) {
    Logger.debug(
      "[LoginLogic] - usernameRules",
      "START - usernameInput: '$usernameInput'",
    );
    Logger.debug(
      "[LoginLogic] - usernameRules",
      "Current username before: '${_model.usernameLogin}'",
    );

    _model.usernameLogin = usernameInput.trim();
    Logger.debug(
      "[LoginLogic] - usernameRules",
      "Username after trim: '${_model.usernameLogin}'",
    );

    if (_model.usernameLogin.isEmpty) {
      _usernameError = "Username tidak boleh kosong";
      Logger.debug(
        "[LoginLogic] - usernameRules",
        "Username empty error set: '$_usernameError'",
      );
    } else if (_model.usernameLogin.length < 2) {
      _usernameError = "Username minimal 2 karakter";
      Logger.debug(
        "[LoginLogic] - usernameRules",
        "Username length error set: '$_usernameError'",
      );
    } else {
      _usernameError = '';
      Logger.debug(
        "[LoginLogic] - usernameRules",
        "Username validation passed",
      );
    }

    notifyListeners();
    Logger.debug("[LoginLogic] - usernameRules", "Listeners notified");
    Logger.debug("[LoginLogic] - usernameRules", "END");
  }

  void passwordRules(String passwordInput) {
    Logger.debug(
      "[LoginLogic] - passwordRules",
      "START - passwordInput: [REDACTED]",
    );
    Logger.debug(
      "[LoginLogic] - passwordRules",
      "Password length: ${passwordInput.length}",
    );

    if (passwordInput.isEmpty) {
      _passwordError = "Password tidak boleh kosong";
      Logger.debug(
        "[LoginLogic] - passwordRules",
        "Password empty error set: '$_passwordError'",
      );
    } else if (passwordInput.length < 8) {
      _passwordError = "Password minimal 8 karakter";
      Logger.debug(
        "[LoginLogic] - passwordRules",
        "Password length error set: '$_passwordError'",
      );
    } else {
      _passwordError = '';
      Logger.debug(
        "[LoginLogic] - passwordRules",
        "Password validation passed",
      );
    }

    notifyListeners();
    Logger.debug("[LoginLogic] - passwordRules", "Listeners notified");
    Logger.debug("[LoginLogic] - passwordRules", "END");
  }

  bool get isLoginButtonEnabled {
    final bool isEnabled =
        _model.usernameLogin.trim().isNotEmpty &&
        _usernameError.isEmpty &&
        _passwordError.isEmpty;

    Logger.debug(
      "[LoginLogic] - isLoginButtonEnabled",
      "Result: $isEnabled (usernameNotEmpty: ${_model.usernameLogin.trim().isNotEmpty}, "
          "usernameErrorEmpty: ${_usernameError.isEmpty}, "
          "passwordErrorEmpty: ${_passwordError.isEmpty})",
    );

    return isEnabled;
  }

  void togglePasswordVisibility() {
    Logger.debug(
      "[LoginLogic] - togglePasswordVisibility",
      "START - Current visibility: $_isPasswordVisible",
    );

    _isPasswordVisible = !_isPasswordVisible;
    Logger.debug(
      "[LoginLogic] - togglePasswordVisibility",
      "Toggled visibility to: $_isPasswordVisible",
    );

    notifyListeners();
    Logger.debug(
      "[LoginLogic] - togglePasswordVisibility",
      "Listeners notified",
    );
    Logger.debug("[LoginLogic] - togglePasswordVisibility", "END");
  }

  // ================ Helper =================
  void _setLoading(bool loading) {
    Logger.debug(
      "[LoginLogic] - _setLoading",
      "START - Current loading: $_isLoading, New loading: $loading",
    );

    _isLoading = loading;
    Logger.debug("[LoginLogic] - _setLoading", "Loading set to: $_isLoading");

    notifyListeners();
    Logger.debug("[LoginLogic] - _setLoading", "Listeners notified");
    Logger.debug("[LoginLogic] - _setLoading", "END");
  }

  void ShowPopup(
    BuildContext context, {
    required String status,
    required String title,
    required String message,
  }) {
    Logger.debug(
      "[LoginLogic] - ShowPopup",
      "START - status: $status, title: '$title', message: '$message'",
    );
    Logger.debug(
      "[LoginLogic] - ShowPopup",
      "Context: ${context.widget.runtimeType}",
    );

    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );

    Logger.info("[LoginLogic] - ShowPopup", "Popup shown: $title - $message");
    Logger.debug("[LoginLogic] - ShowPopup", "END");
  }

  // ================= Business Logic =================
  Future<void> submitLogin(
    BuildContext context,
    String username,
    String password,
  ) async {
    Logger.debug("[LoginLogic] - submitLogin", "START");
    Logger.debug(
      "[LoginLogic] - submitLogin",
      "Parameters - username: '$username', password: [REDACTED]",
    );
    Logger.debug(
      "[LoginLogic] - submitLogin",
      "Context: ${context.widget.runtimeType}",
    );

    _model.usernameLogin = username.trim();
    Logger.debug(
      "[LoginLogic] - submitLogin",
      "Username set to: '${_model.usernameLogin}'",
    );

    _setLoading(true);
    Logger.debug("[LoginLogic] - submitLogin", "Loading started");

    if (_model.usernameLogin.isEmpty || password.isEmpty) {
      Logger.error(
        "[LoginLogic] - submitLogin",
        "Validation failed - usernameEmpty: ${_model.usernameLogin.isEmpty}, passwordEmpty: ${password.isEmpty}",
      );

      _setLoading(false);
      Logger.debug(
        "[LoginLogic] - submitLogin",
        "Loading stopped due to validation error",
      );

      ShowPopup(
        context,
        status: "error",
        title: "Login Gagal",
        message: "Username dan password tidak boleh kosong",
      );
      return;
    }

    Logger.debug("[LoginLogic] - submitLogin", "Input validation passed");

    _model.halfNonce = Utils.randomString(8);
    Logger.debug(
      "[LoginLogic] - submitLogin",
      "Generated halfNonce: ${_model.halfNonce}",
    );

    try {
      Logger.debug("[LoginLogic] - submitLogin", "Starting Step 1: doLogin");
      // Step 1: Login
      await doLogin(context);

      Logger.debug("[LoginLogic] - submitLogin", "Starting Step 2: doVerify");
      // Step 2: Verify challenge response
      await doVerify(context, password);

      Logger.info(
        "[LoginLogic] - submitLogin",
        "Login process completed successfully",
      );

      // 🔔 panggil popup sukses
      /*  ShowPopup(
        context,
        status: "success",
        title: "Login Berhasil",
        message: "Selamat datang kembali ${_model.usernameLogin}!",
      );*/

      Logger.debug("[LoginLogic] - submitLogin", "Redirecting to pond-list");
      // Redirect ke halaman berikut
      toPondList(context);
    } catch (e) {
      Logger.error(
        "[LoginLogic] - submitLogin",
        "Exception occurred: ${e.toString()}",
      );
      Logger.error(
        "[LoginLogic] - submitLogin",
        "Stack trace: ${e.toString()}",
      );

      ShowPopup(
        context,
        status: "error",
        title: "Login Gagal",
        message: e.toString(),
      );
    } finally {
      Logger.debug(
        "[LoginLogic] - submitLogin",
        "Finally block - stopping loading",
      );
      _setLoading(false);
      Logger.debug("[LoginLogic] - submitLogin", "END");
    }
  }

  /// Step 1: Login (ambil salt + fullNonce)
  Future<void> doLogin(BuildContext context) async {
    Logger.debug("[LoginLogic] - doLogin", "START");

    final api = ApiSsoService();
    final repo = LoginRepository(api);

    Logger.debug(
      "[LoginLogic] - doLogin",
      "Username: '${_model.usernameLogin}' (type: ${_model.usernameLogin.runtimeType})",
    );
    Logger.debug(
      "[LoginLogic] - doLogin",
      "HalfNonce: '${_model.halfNonce}' (type: ${_model.halfNonce.runtimeType})",
    );

    Logger.debug("[LoginLogic] - doLogin", "Calling repo.login()");
    final response = await repo.login(_model.usernameLogin, _model.halfNonce);

    Logger.debug("[LoginLogic] - doLogin - response: ", response);

    final errorCode = response['error_code'];
    // FIX: Convert the payload to Map<String, dynamic>
    // final payload =
    //     (response['payload'] as Map?)?.cast<String, dynamic>() ?? {};

    final payload = response['payload'] is Map
        ? Map<String, dynamic>.from(response['payload'])
        : {};

    Logger.debug(
      "[LoginLogic] - doLogin",
      "Response received - errorCode: $errorCode, payload: $payload",
    );

    if (errorCode != "000000") {
      Logger.error(
        "[LoginLogic] - doLogin",
        "Login failed with error code: $errorCode, response: ${response.toString()}",
      );
      throw Exception("Login gagal (code: $errorCode)");
    }

    // --- handle payload manual
    _model.fullNonce = payload['full_nonce']?.toString() ?? "";
    _model.salt = payload['salt']?.toString() ?? "";

    Logger.debug(
      "[LoginLogic] - doLogin",
      "Model updated - salt: ${_model.salt}, fullNonce: ${_model.fullNonce}, "
          "username preserved: ${_model.usernameLogin}, halfNonce preserved: ${_model.halfNonce}",
    );

    Logger.debug("[LoginLogic] - doLogin", "END");
  }

  Future<void> doVerify(BuildContext context, String password) async {
    Logger.debug("[LoginLogic] - doVerify", "START");

    try {
      final api = ApiSsoService();
      final repo = LoginRepository(api);

      final challengeResponse = _calculateChallengeResponse(password);
      final verifyResp = await repo.verifyChallengeResponse(
        challengeResponse ?? "", // challengeResponse duluan
        _model.fullNonce, // baru fullNonce
      );

      final verifyCode = verifyResp['error_code'];
      final payload = verifyResp['payload'] is Map
          ? Map<String, dynamic>.from(verifyResp['payload'])
          : {};

      Logger.debug(
        "[LoginLogic] - doVerify",
        "Verify response - errorCode: $verifyCode, payload: $payload",
      );

      if (verifyCode != "000000") {
        Logger.error(
          "[LoginLogic] - doVerify",
          "Verify failed with error code: $verifyCode, response: ${verifyResp.toString()}",
        );
        throw Exception("Verifikasi gagal (code: $verifyCode)");
      }

      // --- handle payload manual
      final verifyModel = VerifyChallengeResponseModel(
        sessionId: payload['session_id']?.toString() ?? "",
        sessionSecret: payload['session_secret']?.toString() ?? "",
        userData: (payload['user_data'] is Map)
            ? Map<String, dynamic>.from(payload['user_data'] as Map)
            : {},
      );

      Logger.info(
        "[LoginLogic] - doVerify",
        "Verify success - sessionId: ${verifyModel.sessionId}, sessionSecret: [REDACTED], user_data = ${verifyModel.userData}",
      );

      Logger.debug("[LoginLogic] - doVerify - store sessionData and userData to local storage");

      SharedPreference.setLocalStorage("user_data", verifyModel.userData);
      SharedPreference.setLocalStorage("session_id", verifyModel.sessionId);
      SharedPreference.setLocalStorage("session_secret", verifyModel.sessionSecret);

      Logger.debug("[LoginLogic] - doVerify", "END");
    } catch (e, st) {
      Logger.error("[LoginLogic] - doVerify", "Exception occurred: $e");
      Logger.error("[LoginLogic] - doVerify", "Stack trace: $st");

      // lempar lagi supaya bisa ditangani di submitLogin()
      throw Exception("Terjadi kesalahan saat verifikasi: $e");
    }
  }

  String? _calculateChallengeResponse(String password) {
    Logger.debug("[LoginLogic] - _calculateChallengeResponse", "START");
    Logger.debug(
      "[LoginLogic] - _calculateChallengeResponse",
      "Parameters - password: [REDACTED], salt: '${_model.salt}', fullNonce: '${_model.fullNonce}'",
    );

    if (_model.salt.isEmpty || _model.fullNonce.isEmpty) {
      Logger.error(
        "[LoginLogic] - _calculateChallengeResponse",
        "Salt or fullNonce empty - saltEmpty: ${_model.salt.isEmpty}, fullNonceEmpty: ${_model.fullNonce.isEmpty}",
      );
      return null;
    }

    Logger.debug(
      "[LoginLogic] - _calculateChallengeResponse",
      "Generating HMAC for salted password",
    );
    final saltedPassword = Crypto.generateHMAC(password, _model.salt);
    Logger.debug(
      "[LoginLogic] - _calculateChallengeResponse",
      "Salted password generated",
    );

    Logger.debug(
      "[LoginLogic] - _calculateChallengeResponse",
      "Generating HMAC for challenge response",
    );
    final response = Crypto.generateHMAC(_model.fullNonce, saltedPassword);
    Logger.debug(
      "[LoginLogic] - _calculateChallengeResponse",
      "Challenge response generated",
    );

    Logger.debug(
      "[LoginLogic] - _calculateChallengeResponse",
      "Challenge response calculated: $response",
    );

    Logger.debug("[LoginLogic] - _calculateChallengeResponse", "END");
    return response;
  }

  // ================= Navigation =================
  void toOnBoarding(BuildContext context) {
    Logger.debug("[LoginLogic] - toOnBoarding", "START");
    context.go('/on-boarding');
    Logger.info(
      "[LoginLogic] - toOnBoarding",
      "Navigating to on-boarding screen",
    );
    Logger.debug("[LoginLogic] - toOnBoarding", "END");
  }

  void toResetPassword(BuildContext context) {
    Logger.debug("[LoginLogic] - toResetPassword", "START");
    context.go('/reset-password');
    Logger.info(
      "[LoginLogic] - toResetPassword",
      "Navigating to reset-password screen",
    );
    Logger.debug("[LoginLogic] - toResetPassword", "END");
  }

  void toPondList(BuildContext context) {
    Logger.debug("[LoginLogic] - toPondList", "START");
    context.go('/pond-list');
    Logger.info("[LoginLogic] - toPondList", "Navigating to pond-list screen");
    Logger.debug("[LoginLogic] - toPondList", "END");
  }
}
