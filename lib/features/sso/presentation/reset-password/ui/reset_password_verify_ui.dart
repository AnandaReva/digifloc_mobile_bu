
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/logic/reset_password_verify_logic.dart';

// ================= UI =================
class ResetPasswordVerifyUi extends StatelessWidget {
  final String token;

  const ResetPasswordVerifyUi({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final logic = ResetPasswordVerifyLogic(
          context.read<PopupInfoLogic>(), // ✅ ambil dari root
          context.read<PopupConfirmLogic>(),
          token: token,
          onNavigateToLogin: () => context.go('/login', extra: null),
        );
        // Panggil init langsung
        WidgetsBinding.instance.addPostFrameCallback((_) {
          logic.init(context);
        });
        return logic;
      },
      child: Consumer<ResetPasswordVerifyLogic>(
        builder: (context, logic, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("Set New Password"),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => logic.onNavigateToLogin(),
              ),
            ),
            body: const SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: ResetPasswordVerifyContent(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ResetPasswordVerifyContent extends StatelessWidget {
  const ResetPasswordVerifyContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<ResetPasswordVerifyLogic>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Icon(Icons.lock_reset_rounded, size: 80, color: Colors.blue),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            "Reset Your Password",
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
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
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),

        // Reset Password Button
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
            onPressed: logic.isResetButtonEnabled
                ? () async {
                    await logic.submitNewPassword(
                      newPassword: logic.newPasswordController.text.trim(),
                      confirmPassword: logic.confirmPasswordController.text
                          .trim(),
                      onSuccess: () {
                        // Navigasi ke login screen setelah berhasil
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                      },
                    );
                  }
                : null,
            child: const Text(
              "Reset Password",
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
