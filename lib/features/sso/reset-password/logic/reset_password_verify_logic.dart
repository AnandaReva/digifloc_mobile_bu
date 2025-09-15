import 'package:digifloc_mobile_service/features/sso/reset-password/model/reset_password_model.dart';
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
    _model.resetToken = newToken;
    notifyListeners();
  }

  // Safe notify
  void safeNotifyListeners() {
    if (!disposed) notifyListeners();
  }

  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  bool isTokenValid(String? token) {
    // Contoh cek token
    return token != null && token.isNotEmpty;
  }

  Future<void> submitNewPassword(
    BuildContext context, {
    required String? token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (token == null || token.isEmpty) {
      Logger.error("submitNewPassword", "Token tidak valid");
      throw Exception("Token tidak valid");
    }

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Logger.error("submitNewPassword", "Password kosong");
      throw Exception("Password harus diisi");
    }

    if (newPassword != confirmPassword) {
      Logger.error("submitNewPassword", "Password tidak cocok");
      throw Exception("Password tidak cocok");
    }

    Logger.info("submitNewPassword", "Password berhasil di-reset untuk token: $token");
    // Panggil API reset password di sini...
  }

  void backToLoginScreen(BuildContext context) {
    Navigator.pop(context);
  }
}
