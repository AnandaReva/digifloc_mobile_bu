import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/reset_password_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';

class ResetPasswordVerifyLogic extends ChangeNotifier {
  final ResetPasswordModel _model = ResetPasswordModel();

  // Controller untuk input
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Getter token dari model
  String? get token => _model.resetToken;

  // Setter token di model
  void setToken(String newToken) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - setToken",
      "newToken: $newToken",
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

  // Safe notify
  void safeNotifyListeners() {
    if (!disposed) {
      Logger.debug(
        "[ResetPasswordVerifyLogic] - safeNotifyListeners",
        "Notifying listeners",
      );
      notifyListeners();
    } else {
      Logger.warning(
        "[ResetPasswordVerifyLogic] - safeNotifyListeners",
        "Logic disposed, skipping notify",
      );
    }
  }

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

  bool isTokenValid(String? token) {
    Logger.debug(
      "[ResetPasswordVerifyLogic] - isTokenValid",
      "START - token: $token",
    );

    // Contoh cek token
    final bool isValid = token != null && token.isNotEmpty;
    Logger.debug(
      "[ResetPasswordVerifyLogic] - isTokenValid",
      "Token validation result: $isValid",
    );

    return isValid;
  }

  void ShowPopup(
    BuildContext context, {
    required String status,
    required String title,
    required String message,
  }) {
    Logger.debug(
      "[ResetPasswordLogic] - ShowPopup",
      "status=$status, title=$title, message=$message",
    );
    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  Future<void> submitNewPassword(
    BuildContext context, {
    required String? token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    Logger.info("[ResetPasswordVerifyLogic] - submitNewPassword", "called");

    // validasi input sederhana
    if (token == null || token.isEmpty) {
      ShowPopup(
        context,
        status: "error",
        title: "Gagal Reset Password",
        message: "Token tidak valid",
      );
      return;
    }

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      ShowPopup(
        context,
        status: "error",
        title: "Gagal Reset Password",
        message: "Password harus diisi",
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ShowPopup(
        context,
        status: "error",
        title: "Gagal Reset Password",
        message: "Password tidak cocok",
      );
      return;
    }

    Logger.debug(
      "[ResetPasswordVerifyLogic] - submitNewPassword",
      "validation passed, start loading...",
    );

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
          ShowPopup(
            context,
            status: "error",
            title: "Gagal Reset Password",
            message: "Token tidak valid atau sudah kedaluwarsa",
          );
        } else if (errorCode == "403") {
          ShowPopup(
            context,
            status: "error",
            title: "Gagal Reset Password",
            message: "Password tidak memenuhi aturan",
          );
        } else {
          ShowPopup(
            context,
            status: "error",
            title: "Gagal Reset Password",
            message: "Terjadi kesalahan (kode: $errorCode)",
          );
        }

        throw Exception("Reset password gagal dengan kode: $errorCode");
      }

      // ✅ sukses
      ShowPopup(
        context,
        status: "success",
        title: "Berhasil",
        message: "Password Anda berhasil diubah, silakan login kembali.",
      );

      Logger.info(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "password reset success, token=$token",
      );
    } catch (e) {
      Logger.error(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "exception caught: $e",
      );
    } finally {
      Logger.debug(
        "[ResetPasswordVerifyLogic] - submitNewPassword",
        "loading finished",
      );
    }
  }

  Future<Map<String, dynamic>> doSubmitNewPassword(
    String token,
    String password,
  ) async {
    final api = ApiSsoService();
    final repo = ResetPasswordRepository(api);

    Logger.debug(
      "[ResetPasswordVerifyLogic] - doSubmitNewPassword",
      "calling repo.submitNewPassword with token=$token",
    );

    final response = await repo.verifyResetPassword(token, password);

    final errorCode = response['error_code']?.toString();
    final payload = response['payload'] is Map
        ? Map<String, dynamic>.from(response['payload'])
        : {};

    Logger.debug(
      "[ResetPasswordVerifyLogic] - doSubmitNewPassword",
      "response received: errorCode=$errorCode, payload=$payload",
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

    Navigator.pop(context);
    Logger.info(
      "[ResetPasswordVerifyLogic] - backToLoginScreen",
      "Navigating back to login screen",
    );
  }
}
