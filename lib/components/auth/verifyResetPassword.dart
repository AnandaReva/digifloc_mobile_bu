import 'package:digifloc_mobile_service/crypto/crypto.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/components/parts/popUpInfoBox.dart';

class VerifyResetPasswordUI extends StatefulWidget {
  const VerifyResetPasswordUI({super.key});

  @override
  State<VerifyResetPasswordUI> createState() => _VerifyResetPasswordUIState();
}

class _VerifyResetPasswordUIState extends State<VerifyResetPasswordUI> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final VerifyResetPasswordLogic _logic = VerifyResetPasswordLogic();

  @override
  void initState() {
    super.initState();
    Logger.debug("VerifyResetPasswordUI", "📍 Loaded ");
    Logger.debug(
      "VerifyResetPasswordUI Token",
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

/* ----------------------------------------------------------
 * LOGIC CLASS
 * ---------------------------------------------------------- */
class VerifyResetPasswordLogic {
  final _appKey = Utils.getEnv("APP_KEY") ?? '';
  final String token = GlobalVar.resetToken;
  VoidCallback? _onRefreshUI;

  void setRefreshCallback(VoidCallback callback) {
    _onRefreshUI = callback;
  }

  bool isTokenValid(String encryptedToken) {
    try {
      final decryptedToken = Crypto.decryptAES256(encryptedToken, _appKey);
      final parts = decryptedToken?.split('|');
      if (parts == null || parts.length < 2) return false;

      final expireTimestamp = int.tryParse(parts.last) ?? 0;
      final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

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

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload['status'] != 'success' && errorCode != "000") {
        HandleProcessResponse(errorCode.toString(), "");
      } else {
        showDialog(
          context,
          "Success",
          "Your password has been reset successfully.",
        );

        final router = GlobalVar.router;
        if (router != null) {
          router.go("/login");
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

  void HandleProcessResponse(String code, String message) {
    String title;
    String defaultMsg;
    String status;

    switch (code) {
      case "000":
        title = "Sukses";
        defaultMsg = "Proses berhasil";
        status = "success";
        break;
      case "401":
        title = "Unauthorized";
        defaultMsg = "Gagal terotorisasi";
        status = "error";
        break;
      case "403":
        title = "Akses Ditolak";
        defaultMsg = "Anda tidak memiliki akses";
        status = "error";
        break;
      case "400":
        title = "Bad Request";
        defaultMsg = "Input tidak valid";
        status = "warning";
        break;
      case "429":
        title = "Terlalu Banyak Permintaan";
        defaultMsg = "Terlalu banyak permintaan. Silakan coba lagi nanti.";
        status = "error";
        break;
      case "500":
        title = "Kesalahan Server";
        defaultMsg = "Terjadi kesalahan pada server";
        status = "error";
        break;
      default:
        title = "Keslahan Tidak Dikenal";
        defaultMsg = "Terjadi kesalahan tidak dikenal";
        status = "error";
        break;
    }

    _showProcessPopup(title, message.isNotEmpty ? message : defaultMsg, status);
  }

  void _showProcessPopup(String title, String message, String status) {
    GlobalVar.status = status;
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message;
    GlobalVar.popUpInfoBoxVisible = true;

    if (_onRefreshUI != null) {
      _onRefreshUI!();
    }
  }

  void backToLoginScreen(BuildContext context) {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/login");
    }
  }
}
