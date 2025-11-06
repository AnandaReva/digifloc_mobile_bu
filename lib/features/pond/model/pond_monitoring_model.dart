import 'dart:convert';
import 'dart:io';

class PondMonitoringModel {
  final double? temperature;
  final double? ph;
  final double? current;
  final DateTime? timestamp;
  final double? dissolvedOxygen;

  // ✅ Tambahan untuk WebSocket
  WebSocket? wsInstance;
  bool isSubscribed;

  PondMonitoringModel({
    this.temperature,
    this.ph,
    this.current,
    this.timestamp,
    this.dissolvedOxygen,
    this.wsInstance,
    this.isSubscribed = false,
  });

  /// Factory dari JSON WebSocket payload
  factory PondMonitoringModel.fromJson(Map<String, dynamic> json) {
    return PondMonitoringModel(
      temperature: _toDouble(json["temperature"]),
      ph: _toDouble(json["ph"]),
      current: _toDouble(json["current"]),
      timestamp: _parseTimestamp(json["timestamp"]),
      dissolvedOxygen: _toDouble(json["dissolved_oxygen"]),
      // wsInstance dan isSubscribed tetap null/default saat init dari payload
    );
  }

  /// Factory dari raw string (WS message payload)
  factory PondMonitoringModel.fromRawData(String rawData) {
    final decoded = json.decode(rawData);
    if (decoded is Map<String, dynamic>) {
      return PondMonitoringModel.fromJson(decoded);
    }
    return PondMonitoringModel();
  }

  /// Konversi ke Map
  Map<String, dynamic> toJson() {
    return {
      "temperature": temperature,
      "ph": ph,
      "current": current,
      "timestamp": timestamp?.toIso8601String(),
      // wsInstance tidak di-serialize
      "isSubscribed": isSubscribed,
    };
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }
}
