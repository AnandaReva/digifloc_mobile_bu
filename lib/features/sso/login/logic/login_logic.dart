// lib/features/sso/presentation/logic/login_logic.dart
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/sso/model/login_model.dart';

import 'package:flutter/foundation.dart';

class LoginLogic with ChangeNotifier {
  // ================= State =================
  final LoginModel _model = LoginModel();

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

  // ================= Loading Helper =================
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // ================= Business Logic (delegasi ke repository) =================
  Future<void> submitLogin(String username, String password) async {
    _model.usernameLogin = username.trim();
    _setLoading(true);

    if (_model.usernameLogin.isEmpty || password.isEmpty) {
      _setLoading(false);
      return;
    }

    _model.halfNonce = Utils.randomString(8);
    Logger.debug(
      "[LoginLogic] - submitLogin",
      "Generated halfNonce: ${_model.halfNonce}",
    );

    // TODO: panggil repository → _login + _verifyChallengeResponse
    // Di sini hanya atur state, parsing response ke LoginModel

    _setLoading(false);
  }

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
