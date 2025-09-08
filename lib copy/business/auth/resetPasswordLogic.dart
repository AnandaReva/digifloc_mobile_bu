import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/utils/requestHelper.dart";

class ResetPasswordLogic {
  Future<void> submitResetRequest(String email, String trim) async {
    if (email.isEmpty || !email.contains('@')) {
      Logger.error("submitResetRequest", "Invalid email");
      throw Exception("Format email tidak valid");
    }

    try {
      final response = await RequestHelper.authProcess(
        processName: "reset_password",
        params: {"email": email},
      );



      Logger.debug("", "");

      final errorCode = response['error_code'];
      final payload = response['payload'];

      Logger.debug("submitResetRequest", "reset_password response: $payload");

      if (errorCode == 429) {
        final remainingTime = payload['remaining_time'] ?? 60;
        throw Exception("Terlalu banyak permintaan. Tunggu $remainingTime detik sebelum mencoba lagi");
      }

      final expireTime = payload["expire_time"];
      Logger.info("submitResetRequest", "Reset password email sent successfully. Expires in $expireTime seconds");
      
    } catch (e) {
      Logger.error("submitResetRequest", "Reset error: $e");
      if (e.toString().contains("Terlalu banyak permintaan")) {
        rethrow;
      }
      throw Exception("Terjadi kesalahan. Silakan coba lagi nanti");
    }
  }
}