// lib/core/api/api_sso_service.dart

import 'dart:convert';

import 'package:digifloc_mobile_service/core/api/api_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';

class ApiSsoService extends ApiService {
  static final String? _baseUrl =
      Utils.getEnv("BASE_SSO_URL", required: true); 
  static final String? _appKey =
      Utils.getEnv("APP_KEY", required: true); 
  ApiSsoService() : super(_baseUrl!);

  Future<Map<String, dynamic>> process({
    required String processName,
    Map<String, dynamic> params = const {},
  }) async {
    final sortedParams = Utils.deepSortObject(params);

    final encryptedSignature = Crypto.encryptAES256(
      jsonEncode(sortedParams),
      _appKey!,
    );

    Logger.debug("ApiSsoService", "🔏 Signature: $encryptedSignature");

    return await post(
      "process",
      headers: {
        "signature": encryptedSignature,
        "process": processName,
      },
      body: sortedParams,
    );
  }
}
