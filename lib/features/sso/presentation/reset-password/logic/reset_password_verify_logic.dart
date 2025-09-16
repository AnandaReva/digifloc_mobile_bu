import 'package:digifloc_mobile_service/features/sso/model/reset_password_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';

class ResetPasswordVerifyLogic extends ChangeNotifier {
  final ResetPasswordModel _model = ResetPasswordModel();

  // Controller untuk input
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // Getter token dari model
  String? get token => _model.resetToken;

  // Setter token di model
  void setToken(String newToken) {
    Logger.debug("[ResetPasswordVerifyLogic] - setToken", "newToken: $newToken");
    Logger.debug("[ResetPasswordVerifyLogic] - setToken", "Current token before: ${_model.resetToken}");
    
    _model.resetToken = newToken;
    Logger.debug("[ResetPasswordVerifyLogic] - setToken", "Token updated to: ${_model.resetToken}");
    
    notifyListeners();
    Logger.debug("[ResetPasswordVerifyLogic] - setToken", "Listeners notified");

  }

  // Safe notify
  void safeNotifyListeners() {
  
    
    if (!disposed) {
      Logger.debug("[ResetPasswordVerifyLogic] - safeNotifyListeners", "Notifying listeners");
      notifyListeners();
    } else {
      Logger.warning("[ResetPasswordVerifyLogic] - safeNotifyListeners", "Logic disposed, skipping notify");
    }
    

  }

  bool disposed = false;

  @override
  void dispose() {

    
    disposed = true;
    Logger.debug("[ResetPasswordVerifyLogic] - dispose", "disposed set to: $disposed");
    
    newPasswordController.dispose();
    Logger.debug("[ResetPasswordVerifyLogic] - dispose", "newPasswordController disposed");
    
    confirmPasswordController.dispose();
    Logger.debug("[ResetPasswordVerifyLogic] - dispose", "confirmPasswordController disposed");
    
    super.dispose();
    Logger.debug("[ResetPasswordVerifyLogic] - dispose", "Super dispose called");
    Logger.debug("[ResetPasswordVerifyLogic] - dispose", "END");
  }

  bool isTokenValid(String? token) {
    Logger.debug("[ResetPasswordVerifyLogic] - isTokenValid", "START - token: $token");
    
    // Contoh cek token
    final bool isValid = token != null && token.isNotEmpty;
    Logger.debug("[ResetPasswordVerifyLogic] - isTokenValid", "Token validation result: $isValid");

    
    return isValid;
  }

  Future<void> submitNewPassword(
    BuildContext context, {
    required String? token,
    required String newPassword,
    required String confirmPassword,
  }) async {
   
    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "Parameters - token: $token, newPassword: [REDACTED], confirmPassword: [REDACTED]");
    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "Context: ${context.widget.runtimeType}");

    if (token == null || token.isEmpty) {
      Logger.error("[ResetPasswordVerifyLogic] - submitNewPassword", "Token tidak valid - token: $token");
      throw Exception("Token tidak valid");
    }

    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "Token validation passed");

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Logger.error("[ResetPasswordVerifyLogic] - submitNewPassword", "Password kosong - newPassword empty: ${newPassword.isEmpty}, confirmPassword empty: ${confirmPassword.isEmpty}");
      throw Exception("Password harus diisi");
    }

    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "Password fields not empty");

    if (newPassword != confirmPassword) {
      Logger.error("[ResetPasswordVerifyLogic] - submitNewPassword", "Password tidak cocok - newPassword length: ${newPassword.length}, confirmPassword length: ${confirmPassword.length}");
      throw Exception("Password tidak cocok");
    }

    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "Password confirmation matched");

    Logger.info("[ResetPasswordVerifyLogic] - submitNewPassword", "Password berhasil di-reset untuk token: $token");
    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "Proceeding to API call...");
    
    // Panggil API reset password di sini...
    
    Logger.debug("[ResetPasswordVerifyLogic] - submitNewPassword", "END");
  }

  void backToLoginScreen(BuildContext context) {
    Logger.debug("[ResetPasswordVerifyLogic] - backToLoginScreen", "START");
    Logger.debug("[ResetPasswordVerifyLogic] - backToLoginScreen", "Context: ${context.widget.runtimeType}");
    
    Navigator.pop(context);
    Logger.info("[ResetPasswordVerifyLogic] - backToLoginScreen", "Navigating back to login screen");

  }
}