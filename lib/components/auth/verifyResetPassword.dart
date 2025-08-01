import 'package:digifloc_mobile_service/crypto/crypto.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';

class VerifyResetPasswordUI extends StatelessWidget {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final VerifyResetPasswordLogic _logic = VerifyResetPasswordLogic();

  VerifyResetPasswordUI({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.debug("VerifyResetPasswordUI", "📍 Loaded ");
    Logger.debug(
      "VerifyResetPasswordUI Token",
      "🔑 Token: ${GlobalVar.resetToken}",
    );

    final tokenValid = _logic.isTokenValid(_logic._token);
    if (!tokenValid) {
      Logger.error("VerifyResetPasswordUI", "Token is invalid or expired.");
      Future.microtask(() {
        _logic.showDialog(
          context,
          "Token Expired",
          "Please request a new reset link.",
          popAfter: true,
        );
      });

      final router = GlobalVar.router;
      if (router != null) {
        router.go("/login");
      } else {
        Logger.error("LogoutLogic", "Router not initialized.");
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Set New Password")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            IconButton(
              onPressed: () => _logic.backToLoginSCreen(context),
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(height: 20),
            Text("Token Debug: ${_logic._token}"),
            const SizedBox(height: 20),
            TextField(
              controller: _newPasswordController,
              decoration: const InputDecoration(labelText: "New Password"),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmPasswordController,
              decoration: const InputDecoration(labelText: "Confirm Password"),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final newPassword = _newPasswordController.text.trim();
                final confirmPassword = _confirmPasswordController.text.trim();

                await _logic.submitNewPassword(
                  context,
                  token: _logic._token,
                  newPassword: newPassword,
                  confirmPassword: confirmPassword,
                );
              },
              child: const Text("Reset Password"),
            ),
          ],
        ),
      ),
    );
  }
}

class VerifyResetPasswordLogic {
  final _appKey = Utils.getEnv("APP_KEY") ?? '';
  final String _token = GlobalVar.resetToken;

  bool isTokenValid(String encryptedToken) {
    try {
      final decryptedToken = Crypto.decryptAES256(encryptedToken, _appKey);
      Logger.debug(
        "VerifyResetPasswordLogic",
        "Decrypted token: $decryptedToken",
      );
      final parts = decryptedToken?.split('|');
      Logger.debug("VerifyResetPasswordLogic", "Token parts: $parts");
      if (parts!.length < 2) return false;

      final expireTimestamp = int.tryParse(parts.last) ?? 0;
      Logger.debug(
        "VerifyResetPasswordLogic",
        "Token expire timestamp: $expireTimestamp",
      );
      final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      Logger.debug("VerifyResetPasswordLogic", "Current timestamp: $now");

      return now <= expireTimestamp;
    } catch (e) {
      Logger.error("VerifyResetPasswordLogic", "Token decrypt error: $e");
      return false;
    }
  }

  Future<void> submitNewPassword(
    BuildContext context, {
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      showDialog(context, "Field Required", "All fields must be filled.");
      return;
    }

    if (newPassword != confirmPassword) {
      showDialog(context, "Mismatch", "Passwords do not match.");
      return;
    }

    if (newPassword.length < 8) {
      showDialog(
        context,
        "Weak Password",
        "Password must be at least 8 characters.",
      );
      return;
    }

    try {
      final response = await RequestHelper.authProcess(
        processName: "verify_reset_password",
        params: {"token": token, "new_password": newPassword},
      );

      Logger.info(
        "submitNewPassword",
        "Password reset success: ${response['payload']}",
      );

      final errorCode = response['error_code'];
      Logger.debug(
        "VerifyResetPasswordLogic",
        "reset_password response error_code: $errorCode",
      );

      final payload = response['payload'];
      Logger.debug(
        "VerifyResetPasswordLogic",
        "reset_password response payload: $payload",
      );

      Logger.debug(
        "VerifyResetPasswordLogic",
        "reset_password response payload: $payload",
      );

      if (payload['status'] != 'success' && errorCode != 000) {
        Logger.error(
          "VerifyResetPasswordLogic",
          "Error in reset password request, errorCOde: $errorCode ",
        );

        switch (int.tryParse(errorCode)) {
          case 400:
            showDialog(
              context,
              "Bad Request",
             ""
            );
            break;
          case 401:
            showDialog(
              context,
              "Unauthoried",
            ""
            );
            break;
          case 500:
            showDialog(
              context,
              "Server Error",
              "Something went wrong on our end. Please try again later.",
            );
            break;
    
          default:
            showDialog(
              context,
              "Error",
              "An unexpected error occurred. Please try again later.",
            );
        }
      } else {
        // else {
        Logger.debug("VerifyResetPasswordLogic", "Password successfully reset");
        showDialog(
          context,
          "Success",
          "Your password has been reset successfully.",
        );
        // Route to login page after dialog is closed
        Logger.info("LogoutLogic", "Redirecting to login...");
        final router = GlobalVar.router;
        if (router != null) {
          router.go("/login");
        } else {
          Logger.error("LogoutLogic", "Router not initialized.");
        }
      }
    } catch (e) {
      Logger.error("submitNewPassword", "Reset failed: $e");
      showDialog(
        context,
        "Error",
        "Failed to reset password. Please try again.",
      );
    }
  }

  void showDialog(
    BuildContext context,
    String title,
    String message, {
    bool popAfter = false,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Alert",
      pageBuilder: (_, __, ___) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (popAfter) Navigator.of(context).maybePop();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void backToLoginSCreen(BuildContext context) {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/login");
    } else {
      Logger.error("VerifyResetPasswordLogic", "Router not initialized.");
    }
  }
}
