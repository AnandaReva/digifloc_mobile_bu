import 'dart:convert';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:http/http.dart' as http;

abstract class ApiService {
  final String baseUrl;

  ApiService(this.baseUrl);

  Future<Map<String, dynamic>> post(
    String endpoint, {
    required Map<String, dynamic> headers,
    required Map<String, dynamic> body,
  }) async {
    final url = "$baseUrl/$endpoint";
    Logger.info("[ApiService] - post - 📡 POST $url");
    Logger.debug("[ApiService] - post - Headers: $headers");
    Logger.debug("[ApiService] - post - Body: $body");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json", ...headers},
        body: jsonEncode(body),
      );

      Logger.debug("[ApiService] - post - Raw Response: ${response.body}");
      final dynamic decodedData = jsonDecode(response.body);

      // pastikan response di-cast ke Map<String, dynamic>
      if (decodedData is! Map<String, dynamic>) {
        final Map<String, dynamic> convertedData = {};
        (decodedData as Map).forEach((key, value) {
          convertedData[key.toString()] = value;
        });
        return _processResponse(convertedData);
      }

      return _processResponse(decodedData);
    } catch (e, stackTrace) {
      Logger.error("[ApiService] - post - 🚨 Exception: $e\n$stackTrace");
      return {
        "error_code": "999",
        "error_message": e.toString(),
        "payload": <String, dynamic>{},
      };
    }
  }

  Map<String, dynamic> _processResponse(Map<String, dynamic> data) {
    // pastikan error_code selalu string
    final rawErrorCode = data["error_code"]?.toString() ?? "998";
    // ambil 3 digit pertama (kalau panjang < 3, pakai semua)
    final errorCode = rawErrorCode.length >= 3
        ? rawErrorCode.substring(0, 3)
        : rawErrorCode;

    final payload = data["payload"];

    if (errorCode == "000" && payload != null) {
      Logger.info(
        "[ApiService] - post - ✅ Success, ErrorCode: $rawErrorCode (trimmed=$errorCode)",
      );

      return {
        "error_code": errorCode, // sudah dipotong 3 digit
        "payload": payload,
      };
    }

    Logger.warning(
      "[ApiService] - post - ❌ Failed, ErrorCode: $rawErrorCode (trimmed=$errorCode), Message: ${data["error_message"]}",
    );

    return {
      "error_code": errorCode, // sudah dipotong 3 digit
      "error_message": data["error_message"] ?? "Unknown error",
      "payload": payload ?? <String, dynamic>{},
    };
  }
}
