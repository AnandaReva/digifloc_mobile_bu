

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/sso/reset-password/logic/reset_password_verify_logic.dart';
import 'package:flutter/material.dart';

class VerifyResetPasswordUi extends StatefulWidget {
  const VerifyResetPasswordUi({super.key});

  @override
  State<VerifyResetPasswordUi> createState() => _VerifyResetPasswordUiState();
}

class _VerifyResetPasswordUiState extends State<VerifyResetPasswordUi> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final ResetPasswordVerifyLogic _logic = ResetPasswordVerifyLogic();

  @override
  void initState() {
    super.initState();
    Logger.debug("VerifyResetPasswordUi", "📍 Loaded ");
    Logger.debug(
      "VerifyResetPasswordUi Token",
      "🔑 Token: ${GlobalVar.resetToken}",
    );

    // Cek token valid atau expired
    final tokenValid = _logic.isTokenValid(_logic.token);
    if (!tokenValid) {
      Future.microtask(() {
        _logic.showDialog(
          context,
          "Token Expired",
          "Please request a new reset link.",
          popAfter: true,
        );
        final router = GlobalVar.router;
        if (router != null) {
          router.go("/login");
        } else {
          Logger.error("LogoutLogic", "Router not initialized.");
        }
      });
    }

    // Daftarkan callback agar bisa refresh UI kalau popup muncul
    _logic.setRefreshCallback(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Set New Password"),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => _logic.backToLoginScreen(context),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Icon(
                      Icons.lock_reset_rounded,
                      size: 80,
                      color: GlobalVar.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      "Reset Your Password",
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      "Please enter your new password below.",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // New Password
                  TextField(
                    controller: _newPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "New Password",
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Confirm Password
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Confirm Password",
                      prefixIcon: const Icon(Icons.lock_person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reset Password Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: GlobalVar.primaryColor,
                      ),
                      onPressed: () async {
                        final newPassword = _newPasswordController.text.trim();
                        final confirmPassword = _confirmPasswordController.text
                            .trim();

                        await _logic.submitNewPassword(
                          context,
                          token: _logic.token,
                          newPassword: newPassword,
                          confirmPassword: confirmPassword,
                        );

                        setState(() {});
                      },
                      child: const Text(
                        "Reset Password",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Popup Info Box
        if (GlobalVar.popUpInfoBoxVisible)
          PopUpInfoBoxUI(
            onClose: () {
              setState(() {
                GlobalVar.popUpInfoBoxVisible = false;
              });
            },
          ),
      ],
    );
  }
}
