// lib/core/api/api_amin_service.dart


import 'dart:convert';

import 'package:digifloc_mobile_service/core/api/api_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';

class ApiMainService extends ApiService {
  static final String? _baseUrl =
      Utils.getEnv("BASE_MAIN_URL", required: true); 

  ApiMainService() : super(_baseUrl!);

  Future<Map<String, dynamic>> process({
    required String processName,
    required Map<String, dynamic> params,
    Function()? onUnauthorized,
  }) async {
    final sessionId = await SharedPreference.getLocalStorage("session_id");
    final sessionSecret =
        await SharedPreference.getLocalStorage("session_secret");

    final sortedParams = Utils.deepSortObject(params);
    final signature = Crypto.generateHMAC(
      jsonEncode(sortedParams),
      sessionSecret,
    );

    Logger.debug("ApiMainService", "🔑 HMAC: $signature");

    final response = await post(
      "process",
      headers: {
        "session-id": sessionId,
        "signature": signature,
        "process": processName,
      },
      body: sortedParams,
    );

    if (response["error_code"] == "401") {
      onUnauthorized?.call();
    }

    return response;
  }
}
