import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/api_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';

class ApiSsoService extends ApiService {
  static final String? _baseUrl = Utils.getEnv("BASE_SSO_URL", required: true);
  static final String? _appKey = Utils.getEnv("APP_KEY", required: true);

  ApiSsoService() : super(_baseUrl!);

  Future<Map<String, dynamic>> process({
    required String processName,
    Map<String, dynamic> params = const {},
  }) async {
    Logger.info("[ApiSsoService] - process - Start, processName: $processName");
    Logger.debug("[ApiSsoService] - process - Raw Params: $params");

    final sortedParams = Map<String, dynamic>.from(
      Utils.deepSortObject(params),
    );
    Logger.debug("[ApiSsoService] - process - Sorted Params: $sortedParams");

    final encryptedSignature = Crypto.encryptAES256(
      jsonEncode(sortedParams),
      _appKey!,
    );

    Logger.debug(
      "[ApiSsoService] - process - 🔏 Signature: $encryptedSignature",
    );

    final response = await post(
      "process",
      headers: {"signature": encryptedSignature ?? "", "process": processName},
      body: sortedParams,
    );

    Logger.info("[ApiSsoService] - process - Response: $response");
    return response;
  }
}
