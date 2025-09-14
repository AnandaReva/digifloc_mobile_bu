

import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

class ResetPasswordLogic {


  Future<void> submitResetRequest(String email) async {
    if (email.isEmpty || !email.contains('@')) {
      Logger.error("submitResetRequest", "Invalid email");
      throw Exception("Format email tidak valid");
    }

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
    } catch (e) {
      Logger.error("submitResetRequest", "Reset error: $e");
      if (e.toString().contains("Terlalu banyak permintaan")) {
        rethrow;
      }
      throw Exception("Terjadi kesalahan. Silakan coba lagi nanti");
    }
  }
}


