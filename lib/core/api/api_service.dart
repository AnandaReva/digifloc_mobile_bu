// lib/core/api/api_service.dart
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
    Logger.info("ApiService", "📡 POST $url");

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          ...headers,
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      Logger.debug("ApiService", "✅ Raw Response: $data");

      final errorCode = data["error_code"]?.toString();
      final payload = data["payload"];

      if (errorCode != null &&
          errorCode.startsWith("000") &&
          payload != null) {
        // success
        return {
          "success": true,
          "error_code": errorCode,
          "payload": payload,
        };
      }

      return {
        "success": false,
        "error_code": errorCode ?? "998",
        "error_message": data["error_message"] ?? "Unknown error",
        "payload": payload ?? {},
      };
    } catch (e) {
      Logger.error("ApiService", "🚨 Exception: $e");
      return {
        "success": false,
        "error_code": "999",
        "error_message": e.toString(),
        "payload": {},
      };
    }
  }
}
