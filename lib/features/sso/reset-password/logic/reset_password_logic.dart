import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/reset-password/model/reset_password_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';

class ResetPasswordLogic extends ChangeNotifier {
  ResetPasswordModel state = ResetPasswordModel();

  String get emailError => state.emailError;
  bool get isLoading => state.isLoading;

  void setResetToken(String token) {
    state = state.copyWith(resetToken: token);
    notifyListeners();
  }

  String? get resetToken => state.resetToken;

  void emailRules(String value) {
    String error = "";
    if (value.isEmpty) {
      error = "Email tidak boleh kosong";
    } else if (!value.contains("@")) {
      error = "Format email tidak valid";
    }
    state = state.copyWith(emailError: error);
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

  Future<void> submitResetRequest(BuildContext context, String email) async {
    emailRules(email);
    if (state.emailError.isNotEmpty) return;

    state = state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final api = ApiSsoService();
      final repo = ResetPasswordRepository(api);

      final response = await repo.resetPassword(email);
      final errorCode = response['error_code'];
      final payload = response['payload'];

      Logger.debug("[ResetPasswordLogic]submitResetRequest", "reset_password response: $payload");

      if (errorCode == 429) {
        final remainingTime = payload['remaining_time'] ?? 60;
        Logger.debug(
          "[ResetPasswordLogic] - submitResetPassword - too many try, remaining time: ",
          remainingTime,
        );

        // 🔔 panggil popup error
        ShowPopup(
          context,
          status: "error",
          title: "Terlalu Banyak Permintaan",
          message: "Tunggu $remainingTime detik sebelum mencoba lagi",
        );
        return;
      }

      final expireTime = payload["expire_time"];
      Logger.info(
        "submitResetRequest",
        "Reset password email sent successfully. Expires in $expireTime seconds",
      );

      // 🔔 panggil popup sukses
      ShowPopup(
        context,
        status: "success",
        title: "Link Terkirim",
        message: "Cek email Anda, link reset berlaku $expireTime detik.",
      );

      state = state.copyWith(expireTime: expireTime);
    } catch (e) {
      Logger.error("[ResetPasswordLogic]submitResetRequest", "Reset error: $e");

      // 🔔 popup error
      ShowPopup(
        context,
        status: "error",
        title: "Gagal Reset Password",
        message: e.toString(),
      );
    } finally {
      state = state.copyWith(isLoading: false);
      notifyListeners();
    }
  }

  ///
  void toLoginPage() {
    Logger.debug("[ResetPasswordLogic][ResetPasswordLogic] - toLoginPage");
    final appRouter = AppRouter(isAuthenticated: false);
    appRouter.router.go("/login");
  }
}
