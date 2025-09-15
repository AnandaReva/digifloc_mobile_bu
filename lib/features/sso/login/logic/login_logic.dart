// lib/features/sso/presentation/logic/login_logic.dart
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/repository/sso/login_repository.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/login_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
    _model.usernameLogin = usernameInput.trim();

    if (_model.usernameLogin.isEmpty) {
      _usernameError = "Username tidak boleh kosong";
    } else if (_model.usernameLogin.length < 2) {
      _usernameError = "Username minimal 2 karakter";
    } else {
      _usernameError = '';
    }
    notifyListeners();
  }

  void passwordRules(String passwordInput) {
    if (passwordInput.isEmpty) {
      _passwordError = "Password tidak boleh kosong";
    } else if (passwordInput.length < 8) {
      _passwordError = "Password minimal 8 karakter";
    } else {
      _passwordError = '';
    }
    notifyListeners();
  }

  bool get isLoginButtonEnabled =>
      _model.usernameLogin.trim().isNotEmpty &&
      _usernameError.isEmpty &&
      _passwordError.isEmpty;

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  // ================ Helper =================
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void ShowPopup(
    BuildContext context, {
    required String status,
    required String title,
    required String message,
  }) {
    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  // ================= Business Logic =================
  Future<void> submitLogin(
    BuildContext context,
    String username,
    String password,
  ) async {
    _model.usernameLogin = username.trim();
    _setLoading(true);

    if (_model.usernameLogin.isEmpty || password.isEmpty) {
      _setLoading(false);

      ShowPopup(
        context,
        status: "error",
        title: "Login Gagal",
        message: "Username dan password tidak boleh kosong",
      );
      return;
    }

    _model.halfNonce = Utils.randomString(8);
    Logger.debug(
      "[LoginLogic] - submitLogin",
      "Generated halfNonce: ${_model.halfNonce}",
    );

    try {
      // Step 1: Login
      await doLogin(context);

      // Step 2: Verify challenge response
      await doVerify(context, password);

      // 🔔 panggil popup sukses

      ShowPopup(
        context,
        status: "success",
        title: "Login Berhasil",
        message: "Selamat datang kembali ${_model.usernameLogin}!",
      );

      // Redirect ke halaman berikut
      final appRouter = AppRouter(isAuthenticated: true);
      appRouter.router.go('/pond-list');
    } catch (e) {
      Logger.error("[LoginLogic] - submitLogin error", e.toString());

      ShowPopup(
        context,
        status: "error",
        title: "Login Gagal",
        message: e.toString(),
      );
    } finally {
      _setLoading(false);
    }
  }

  /// Step 1: Login (ambil salt + fullNonce)
  Future<void> doLogin(BuildContext context) async {
    final api = ApiSsoService();
    final repo = LoginRepository(api);

    final response = await repo.login(_model.usernameLogin, _model.halfNonce);

    final errorCode = response['error_code'];
    final payload = response['payload'];

    if (errorCode != 0) {
      Logger.error("[LoginLogic] - login failed", response.toString());
      throw Exception("Login gagal (code: $errorCode)");
    }

    // update model dari payload
    _model = LoginModel.fromPayload(payload)
      ..usernameLogin = _model.usernameLogin
      ..halfNonce = _model.halfNonce;

    Logger.debug(
      "[LoginLogic] - doLogin",
      "Payload OK, salt=${_model.salt}, fullNonce=${_model.fullNonce}",
    );
  }

  /// Step 2: Verify challenge response
  Future<void> doVerify(BuildContext context, String password) async {
    final api = ApiSsoService();
    final repo = LoginRepository(api);

    final challengeResponse = _calculateChallengeResponse(password);
    _model.challengeResponse = challengeResponse ?? "";

    final verifyResp = await repo.verifyChallengeResponse(
      _model.halfNonce,
      _model.challengeResponse,
    );

    final verifyCode = verifyResp['error_code'];
    if (verifyCode != 0) {
      Logger.error("[LoginLogic] - verify failed", verifyResp.toString());
      throw Exception("Verifikasi gagal (code: $verifyCode)");
    }

    _model.sessionId = verifyResp['payload']['session_id'] ?? "";
    _model.sessionSecret = verifyResp['payload']['session_secret'] ?? "";

    Logger.info("[LoginLogic] - verify success", verifyResp.toString());
  }

  String? _calculateChallengeResponse(String password) {
    if (_model.salt.isEmpty || _model.fullNonce.isEmpty) {
      Logger.error("_calculateChallengeResponse", "Salt / fullNonce kosong");
      return null;
    }

    final saltedPassword = Crypto.generateHMAC(password, _model.salt);
    final response = Crypto.generateHMAC(_model.fullNonce, saltedPassword);

    Logger.debug(
      "_calculateChallengeResponse",
      "Challenge response calculated: $response",
    );
    return response;
  }

  // ================= Navigation =================
  void toOnBoarding() {
    Logger.debug("[LoginLogic] - toOnBoarding");
    final appRouter = AppRouter(isAuthenticated: false);
    appRouter.router.go('/on-boarding');
  }

  void toResetPassword() {
    Logger.debug("[LoginLogic] - toResetPassword");
    final appRouter = AppRouter(isAuthenticated: false);
    appRouter.router.go('/reset-password');
  }
}
