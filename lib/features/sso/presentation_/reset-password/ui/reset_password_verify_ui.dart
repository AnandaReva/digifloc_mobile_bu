import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/logic/reset_password_verify_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ResetPasswordVerifyUi extends StatelessWidget {
  const ResetPasswordVerifyUi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ResetPasswordVerifyLogic>(
      builder: (context, logic, _) {
        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                title: const Text("Set New Password"),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => logic.backToLoginScreen(context),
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
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          "Reset Your Password",
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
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
                        controller: logic.newPasswordController,
                        obscureText: !logic.isNewPasswordVisible,
                        onChanged: logic.newPasswordRules,
                        decoration: InputDecoration(
                          labelText: "New Password",
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              logic.isNewPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: logic.toggleNewPasswordVisibility,
                          ),
                          errorText: logic.newPasswordError.isNotEmpty
                              ? logic.newPasswordError
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password
                      TextField(
                        controller: logic.confirmPasswordController,
                        obscureText: !logic.isConfirmPasswordVisible,
                        onChanged: (value) => logic.confirmPasswordRules(
                          value,
                          logic.newPasswordController.text,
                        ),
                        decoration: InputDecoration(
                          labelText: "Confirm Password",
                          prefixIcon: const Icon(Icons.lock_person),
                          suffixIcon: IconButton(
                            icon: Icon(
                              logic.isConfirmPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: logic.toggleConfirmPasswordVisibility,
                          ),
                          errorText: logic.confirmPasswordError.isNotEmpty
                              ? logic.confirmPasswordError
                              : null,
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
                            backgroundColor: logic.isResetButtonEnabled
                                ? Colors.blue
                                : Colors.grey,
                          ),
                          onPressed: logic.isResetButtonEnabled && !logic.isLoading
                              ? () async {
                                  await logic.submitNewPassword(
                                    context,
                                    token: logic.token,
                                    newPassword: logic.newPasswordController.text.trim(),
                                    confirmPassword: logic.confirmPasswordController.text.trim(),
                                  );
                                }
                              : null,
                          child: logic.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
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

            // Loading overlay
            if (logic.isLoading)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        );
      },
    );
  }
}
