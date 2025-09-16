import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/reset_password_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ResetPasswordLogic extends ChangeNotifier {
  ResetPasswordModel state = ResetPasswordModel();

  String get emailError => state.emailError;
  bool get isLoading => state.isLoading;

  void setResetToken(String token) {
    Logger.debug(
      "[ResetPasswordLogic] - setResetToken",
      "called with token: $token",
    );
    state = state.copyWith(resetToken: token);
    Logger.debug(
      "[ResetPasswordLogic] - setResetToken",
      "state updated: resetToken=${state.resetToken}",
    );
    notifyListeners();
  }

  String? get resetToken => state.resetToken;

  void emailRules(String value) {
    Logger.debug(
      "[ResetPasswordLogic] - emailRules",
      "called with value: $value",
    );

    String error = "";
    if (value.isEmpty) {
      error = "Email tidak boleh kosong";
    } else if (!value.contains("@")) {
      error = "Format email tidak valid";
    }

    Logger.debug(
      "[ResetPasswordLogic] - emailRules",
      "validation result: $error",
    );

    state = state.copyWith(emailError: error);
    Logger.debug(
      "[ResetPasswordLogic] - emailRules",
      "state updated: emailError=${state.emailError}",
    );
    notifyListeners();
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

  Future<void> submitResetRequest(BuildContext context, String email) async {
    Logger.info(
      "[ResetPasswordLogic] - submitResetRequest",
      "called with email: $email",
    );

    emailRules(email);
    if (state.emailError.isNotEmpty) {
      Logger.debug(
        "[ResetPasswordLogic] - submitResetRequest",
        "email validation failed: ${state.emailError}",
      );
      return;
    }

    Logger.debug(
      "[ResetPasswordLogic] - submitResetRequest",
      "start loading...",
    );
    state = state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final api = ApiSsoService();
      final repo = ResetPasswordRepository(api);

      Logger.debug(
        "[ResetPasswordLogic] - submitResetRequest",
        "calling repo.resetPassword with email=$email",
      );
      final response = await repo.resetPassword(email);

      final errorCode = response['error_code'];
      final payload = response['payload'];

      Logger.debug(
        "[ResetPasswordLogic] - submitResetRequest",
        "response received: errorCode=$errorCode, payload=$payload",
      );

      if (errorCode == 429) {
        final remainingTime = payload['remaining_time'] ?? 60;
        Logger.debug(
          "[ResetPasswordLogic] - submitResetRequest",
          "too many requests, remainingTime=$remainingTime",
        );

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
        "[ResetPasswordLogic] - submitResetRequest",
        "reset success, expireTime=$expireTime",
      );

      ShowPopup(
        context,
        status: "success",
        title: "Link Terkirim",
        message: "Cek email Anda, link reset berlaku $expireTime detik.",
      );

      state = state.copyWith(expireTime: expireTime);
      Logger.debug(
        "[ResetPasswordLogic] - submitResetRequest",
        "state updated: expireTime=${state.expireTime}",
      );
    } catch (e) {
      Logger.error(
        "[ResetPasswordLogic] - submitResetRequest",
        "exception caught: $e",
      );

      ShowPopup(
        context,
        status: "error",
        title: "Gagal Reset Password",
        message: e.toString(),
      );
    } finally {
      state = state.copyWith(isLoading: false);
      Logger.debug(
        "[ResetPasswordLogic] - submitResetRequest",
        "loading finished, isLoading=${state.isLoading}",
      );
      notifyListeners();
    }
  }

  void toLoginPage(BuildContext context) {
    Logger.debug("[ResetPasswordLogic] - toLoginPage");
    context.go('/login');
    Logger.info(
      "[ResetPasswordLogic] - toLoginPage",
      "Navigating login screen",
    );

  }

  static void HandleIncomingUri(
    Uri? uri,
    GoRouter router,
    ResetPasswordLogic logic,
  ) {
    Logger.debug(
      "[ResetPasswordLogic] - HandleIncomingUri",
      "called with uri=$uri",
    );

    if (uri == null) return;

    Logger.info(
      "[ResetPasswordLogic] - HandleIncomingUri",
      "📨 Received deep link: $uri",
    );

    if (uri.scheme == 'digifloc' && uri.host == 'reset-password-verify') {
      final token = uri.queryParameters['token'];
      Logger.info(
        "[ResetPasswordLogic] - HandleIncomingUri",
        "📨 Token extracted: $token",
      );

      if (token != null && token.isNotEmpty) {
        Logger.debug(
          "[ResetPasswordLogic] - HandleIncomingUri",
          "saving token via setResetToken",
        );
        logic.setResetToken(token);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          Logger.debug(
            "[ResetPasswordLogic] - HandleIncomingUri",
            "navigating to /reset-password-verify",
          );
          router.go('/reset-password-verify');
        });
      }
    }
  }
}
