import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/sso/reset-password/model/reset_password_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/globalVar.dart';

class ResetPasswordLogic extends ChangeNotifier {
  ResetPasswordModel state = ResetPasswordModel();

  String get emailError => state.emailError;
  bool get isLoading => state.isLoading;


  void setResetToken(String token) {
    state = state.copyWith(resetToken: token);
    notifyListeners();
  }

  String? get resetToken => state.resetToken;

  void closePopup() {
    GlobalVar.popUpInfoBoxVisible = false;
    notifyListeners();
  }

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

  Future<void> submitResetRequest(String email) async {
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

      Logger.debug("submitResetRequest", "reset_password response: $payload");

      if (errorCode == 429) {
        final remainingTime = payload['remaining_time'] ?? 60;
        throw Exception(
          "Terlalu banyak permintaan. Tunggu $remainingTime detik sebelum mencoba lagi",
        );
      }

      final expireTime = payload["expire_time"];
      Logger.info(
        "submitResetRequest",
        "Reset password email sent successfully. Expires in $expireTime seconds",
      );

      state = state.copyWith(expireTime: expireTime);
      GlobalVar.popUpInfoBoxVisible = true;
    } catch (e) {
      Logger.error("submitResetRequest", "Reset error: $e");
      rethrow;
    } finally {
      state = state.copyWith(isLoading: false);
      notifyListeners();
    }
  }

  ///
  void toLoginPage(){
    Logger.debug("[ResetPasswordLogic] - toLoginPage");
    final appRouter = AppRouter(isAuthenticated: false);
    appRouter.router.go("/login");
  }

}
