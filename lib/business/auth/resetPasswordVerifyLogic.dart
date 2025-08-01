import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/utils/requestHelper.dart";

class ResetPasswordVerifyLogic {
  Future<void> submitNewPassword({
    required String signature,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Logger.error("submitNewPassword", "Empty fields");
      throw Exception("Semua field harus diisi");
    }

    if (newPassword != confirmPassword) {
      Logger.error("submitNewPassword", "Password mismatch");
      throw Exception("Password tidak cocok");
    }

    if (newPassword.length < 8) {
      Logger.error("submitNewPassword", "Password too short");
      throw Exception("Password minimal 8 karakter");
    }

    try {
      final response = await RequestHelper.authProcess(
        processName: "reset_password_verify_url",
        params: {"signature": signature, "new_password": newPassword},
      );

      Logger.info(
        "submitNewPassword",
        "Password successfully reset: ${response['payload']}",
      );
    } catch (e) {
      Logger.error("submitNewPassword", "Reset error: $e");
      throw Exception("Gagal mengubah password. Silakan coba lagi");
    }
  }
}