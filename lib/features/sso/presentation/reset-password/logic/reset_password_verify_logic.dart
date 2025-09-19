import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/reset_password_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';

class ResetPasswordVerifyLogic extends ChangeNotifier {
  // ================= State =================
  final ResetPasswordModel _model = ResetPasswordModel();
  bool _isLoading = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _newPasswordError = '';
  String _confirmPasswordError = '';

  // ================= Dependencies =================
  final PopupInfoLogic popupInfoLogic;
  final Function() onNavigateToLogin;

  // ================= Constructor =================
  ResetPasswordVerifyLogic({
    required this.popupInfoLogic,
    required this.onNavigateToLogin,
  });

  // ================= Getters =================
  bool get isLoading => _isLoading;
  bool get isNewPasswordVisible => _isNewPasswordVisible;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible;
  String get newPasswordError => _newPasswordError;
  String get confirmPasswordError => _confirmPasswordError;
  String? get token => _model.resetToken;

  // ================= UI Logic =================
  void newPasswordRules(String passwordInput) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - newPasswordRules",
      "START - passwordInput: [REDACTED]",
    );

    if (passwordInput.isEmpty) {
      _newPasswordError = "Password tidak boleh kosong";
    } else if (passwordInput.length < 8) {
      _newPasswordError = "Password minimal 8 karakter";
    } else {
      _newPasswordError = '';
    }

    notifyListeners();
  }

  void confirmPasswordRules(String passwordInput, String newPassword) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - confirmPasswordRules",
      "START - passwordInput: [REDACTED]",
    );

    if (passwordInput.isEmpty) {
      _confirmPasswordError = "Konfirmasi password tidak boleh kosong";
    } else if (passwordInput != newPassword) {
      _confirmPasswordError = "Password tidak cocok";
    } else {
      _confirmPasswordError = '';
    }

    notifyListeners();
  }

  bool get isResetButtonEnabled {
    return _model.resetToken != null &&
        _model.resetToken!.isNotEmpty &&
        _newPasswordError.isEmpty &&
        _confirmPasswordError.isEmpty &&
        newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty;
  }

  void toggleNewPasswordVisibility() {
    _isNewPasswordVisible = !_isNewPasswordVisible;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    notifyListeners();
  }

  // ================= Helper Methods =================
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _showPopup(String status, String title, String message) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - _showPopup",
      "status=$status, title=$title, message=$message",
    );
    popupInfoLogic.show(status: status, title: title, message: message);
  }

  // ================= Business Logic =================
  // Setter token di model
  void setToken(String newToken) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - setToken",
      "START - newToken: $newToken",
    );
    Logger.debug(
      "[ResetPasswordVerifyLogic] - setToken",
      "Current token before: ${_model.resetToken}",
    );

    _model.resetToken = newToken;
    Logger.debug(
      "[ResetPasswordVerifyLogic] - setToken",
      "Token updated to: ${_model.resetToken}",
    );

    notifyListeners();
    Logger.debug("[ResetPasswordVerifyLogic] - setToken", "Listeners notified");
  }

  bool isTokenValid(String? token) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - isTokenValid",
      "START - token: $token",
    );

    final bool isValid = token != null && token.isNotEmpty;
    Logger.debug(
      "[ResetPasswordVerifyLogic] - isTokenValid",
      "Token validation result: $isValid",
    );

    return isValid;
  }

  Future<void> submitNewPassword(
    BuildContext context, {
    required String? token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    Logger.info("[ResetPasswordVerifyLogic] - submitNewPassword", "START");

    // Validasi input
    if (token == null || token.isEmpty) {
      Logger.warning(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "Token is null or empty",
      );
      _showPopup(
        "error",
        "Gagal Reset Password",
        "Token tidak valid",
      );
      return;
    }

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Logger.warning(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "Password fields are empty",
      );
      _showPopup(
        "error",
        "Gagal Reset Password",
        "Password harus diisi",
      );
      return;
    }

    if (newPassword != confirmPassword) {
      Logger.warning(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "Passwords do not match",
      );
      _showPopup(
        "error",
        "Gagal Reset Password",
        "Password tidak cocok",
      );
      return;
    }

    Logger.debug(
      "[ResetPasswordVerifyLogic] - submitNewPassword",
      "Validation passed, starting API call",
    );

    _setLoading(true);

    try {
      final response = await doSubmitNewPassword(token, newPassword);

      final errorCode = response['error_code'];
      final payload = response['payload'] ?? {};

      if (errorCode != "000") {
        Logger.error(
          "[ResetPasswordVerifyLogic] - submitNewPassword",
          "API failed with error code: $errorCode",
        );

        if (errorCode == "401") {
          _showPopup(
            "error",
            "Gagal Reset Password",
            "Token tidak valid atau sudah kedaluwarsa",
          );
        } else if (errorCode == "403") {
          _showPopup(
            "error",
            "Gagal Reset Password",
            "Password tidak memenuhi aturan",
          );
        } else {
          _showPopup(
            "error",
            "Gagal Reset Password",
            "Terjadi kesalahan (kode: $errorCode)",
          );
        }

        throw Exception("Reset password gagal dengan kode: $errorCode");
      }

      // ✅ Success
      Logger.info(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "Password reset successful, token=$token",
      );
      
      _showPopup(
        "success",
        "Berhasil",
        "Password Anda berhasil diubah, silakan login kembali.",
      );

      // Navigate to login after success
      Future.delayed(const Duration(seconds: 2), () {
        onNavigateToLogin();
      });

    } catch (e) {
      Logger.error(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "Exception caught: $e",
      );
    } finally {
      _setLoading(false);
      Logger.debug(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "Loading finished",
      );
    }
  }

  Future<Map<String, dynamic>> doSubmitNewPassword(
    String token,
    String password,
  ) async {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - doSubmitNewPassword",
      "START - token: $token",
    );

    final api = ApiSsoService();
    final repo = ResetPasswordRepository(api);

    Logger.debug(
      "[ResetPasswordVerifyLogic] - doSubmitNewPassword",
      "Calling repo.verifyResetPassword",
    );

    final response = await repo.verifyResetPassword(token, password);

    final errorCode = response['error_code']?.toString();
    final payload = response['payload'] is Map
        ? Map<String, dynamic>.from(response['payload'])
        : {};

    Logger.debug(
      "[ResetPasswordVerifyLogic] - doSubmitNewPassword",
      "Response received: errorCode=$errorCode, payload=$payload",
    );

    return {
      "error_code": errorCode,
      "payload": payload,
      "raw_response": response,
    };
  }

  void backToLoginScreen(BuildContext context) {
    Logger.debug("[ResetPasswordVerifyLogic] - backToLoginScreen", "START");
    Logger.debug(
      "[ResetPasswordVerifyLogic] - backToLoginScreen",
      "Context: ${context.widget.runtimeType}",
    );

    onNavigateToLogin();
    Logger.info(
      "[ResetPasswordVerifyLogic] - backToLoginScreen",
      "Navigating back to login screen",
    );
  }

  // ================= Controllers =================
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    Logger.debug(
      "[ResetPasswordVerifyLogic] - dispose",
      "disposed set to: $disposed",
    );

    newPasswordController.dispose();
    Logger.debug(
      "[ResetPasswordVerifyLogic] - dispose",
      "newPasswordController disposed",
    );

    confirmPasswordController.dispose();
    Logger.debug(
      "[ResetPasswordVerifyLogic] - dispose",
      "confirmPasswordController disposed",
    );

    super.dispose();
    Logger.debug(
      "[ResetPasswordVerifyLogic] - dispose",
      "Super dispose called",
    );
    Logger.debug("[ResetPasswordVerifyLogic] - dispose", "END");
  }
}