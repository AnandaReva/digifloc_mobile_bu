// lib/features/sso/presentation/reset-password/logic/reset_password_logic.dart
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/reset_password_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordLogic extends ChangeNotifier {
  final className = "[ResetPasswordLogic]";
  // ================= State =================
  ResetPasswordModel _state = ResetPasswordModel();

  // ================= Dependencies =================
  final PopupInfoLogic popupInfoLogic;
  final Function() onNavigateToLogin;

  ResetPasswordLogic({
    required this.popupInfoLogic,
    required this.onNavigateToLogin,
  });

  // ================= Getters =================
  String get emailError => _state.emailError;
  bool get isLoading => _state.isLoading;
  String? get resetToken => _state.resetToken;
  int? get expireTime => _state.expireTime;

  // ================= UI Logic =================
  void setResetToken(String token) {
    Logger.debug("$className - setResetToken", "called with token: $token");
    _state = _state.copyWith(resetToken: token);
    Logger.debug(
      "$className - setResetToken",
      "state updated: resetToken=${_state.resetToken}",
    );
    notifyListeners();
  }

  void emailRules(String value) {
    Logger.debug("$className - emailRules", "called with value: $value");

    String error = "";
    if (value.isEmpty) {
      error = "Email tidak boleh kosong";
    } else if (!value.contains("@")) {
      error = "Format email tidak valid";
    }

    Logger.debug("$className - emailRules", "validation result: $error");

    _state = _state.copyWith(emailError: error);
    Logger.debug(
      "$className - emailRules",
      "state updated: emailError=${_state.emailError}",
    );
    notifyListeners();
  }

  // ================ Helper =================
  void _setLoading(bool loading) {
    _state = _state.copyWith(isLoading: loading);
    notifyListeners();
  }

  void _showPopup(String status, String title, String message) {
    Logger.info("$className- _showPopup", "Popup [$status] - $title: $message");
    popupInfoLogic.show(
      status: status, // "success" | "error" | "info"
      title: title,
      message: message,
    );
  }

  // ================= Business Logic =================
  Future<void> submitResetRequest(String email) async {
    Logger.info("$className - submitResetRequest", "called with email: $email");

    emailRules(email);
    if (_state.emailError.isNotEmpty) {
      Logger.debug(
        "$className - submitResetRequest",
        "email validation failed: ${_state.emailError}",
      );
      return;
    }

    Logger.debug("$className - submitResetRequest", "start loading...");
    _setLoading(true);

    try {
      final response = await doResetPassword(email);

      final errorCode = response['error_code'];
      final payload = response['payload'] ?? {};

      if (errorCode != "000") {
        Logger.error(
          "$className - submitResetRequest",
          "Reset password failed with error code: $errorCode",
        );

        if (errorCode == "401") {
          _showPopup("error", "Gagal Reset Password", "Email tidak terdaftar");
        } else if (errorCode == "429") {
          final remainingTime = payload['remaining_time'] ?? 60;
          _showPopup(
            "error",
            "Terlalu Banyak Permintaan",
            "Tunggu $remainingTime detik sebelum mencoba lagi",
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

      // sukses
      final expireTime = payload["expire_time"];
      _showPopup(
        "success",
        "Link Terkirim",
        "Cek email Anda, link reset berlaku $expireTime detik.",
      );

      _state = _state.copyWith(expireTime: expireTime);
      Logger.debug(
        "$className - submitResetRequest",
        "state updated: expireTime=${_state.expireTime}",
      );
    } catch (e) {
      Logger.error("$className - submitResetRequest", "exception caught: $e");
    } finally {
      _setLoading(false);
      Logger.debug(
        "$className - submitResetRequest",
        "loading finished, isLoading=${_state.isLoading}",
      );
    }
  }

  Future<Map<String, dynamic>> doResetPassword(String email) async {
    final api = ApiSsoService();
    final repo = ResetPasswordRepository(api);

    Logger.debug(
      "$className - doResetPassword",
      "calling repo.resetPassword with email=$email",
    );

    final response = await repo.resetPassword(email);

    final errorCode = response['error_code']?.toString();
    final payload = response['payload'] is Map
        ? Map<String, dynamic>.from(response['payload'])
        : {};

    Logger.debug(
      "$className - doResetPassword",
      "response received: errorCode=$errorCode, payload=$payload",
    );

    return {
      "error_code": errorCode,
      "payload": payload,
      "raw_response": response,
    };
  }

  // ================= Navigation =================
  void toLoginPage() {
    Logger.debug("$className - toLoginPage");
    onNavigateToLogin();
    Logger.info("$className - toLoginPage", "Navigating login screen");
  }

  void HandleIncomingUri(Uri? uri, GoRouter router, ResetPasswordLogic logic) {
    Logger.debug("$className - HandleIncomingUri", "called with uri=$uri");

    if (uri == null) return;

    Logger.info(
      "$className - HandleIncomingUri",
      "📨 Received deep link: $uri",
    );

    if (uri.scheme == 'digifloc' && uri.host == 'reset-password-verify') {
      final token = uri.queryParameters['token'];
      Logger.info(
        "$className - HandleIncomingUri",
        "📨 Token extracted: $token",
      );

      if (token != null && token.isNotEmpty) {
        Logger.debug(
          "$className - HandleIncomingUri",
          "saving token via setResetToken",
        );
        logic.setResetToken(token);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          Logger.debug(
            "$className - HandleIncomingUri",
            "navigating to /reset-password-verify",
          );
          router.go('/reset-password-verify');
        });
      }
    }
  }
}
