// lib/core/repository/sso/reset_password_repository.dart


import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';

class ResetPasswordRepository {
  final ApiSsoService api;

  ResetPasswordRepository(this.api);

  Future<Map<String, dynamic>> resetPassword(String email) async {
    return await api.process(
      processName: "reset_passsword",
      params: {
        "email": email,
      
      },
    );
  }
  Future<Map<String, dynamic>> verifyResetPassword(String token, String newPassword) async {
    return await api.process(
      processName: "verify_reset_password",
      params: {
        "token": token,
        "new_password": newPassword,
      },
    );
  }



}
