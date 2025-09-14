// lib/features/sso/presentation/logic/resetPasswordVerifyLogic.dart
import "package:digifloc_mobile_service/core/utils/logger.dart";
import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';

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
      final api = ApiSsoService();
      final repo = ResetPasswordRepository(api);

      final response = await repo.verifyResetPassword(signature, newPassword);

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
