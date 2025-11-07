import 'package:digifloc_mobile_service/core/config/app_constants.dart';

class PondModel {
  final int id;
  final String name;
  final int status;
  final String address;
  final int lastActivityTimestamp;
  final Map<String, dynamic> data; // ekstra info
  final int provinceId;
  final String provinceName;
  final int cityId;
  final String cityName;

  // Sensor Data
  final String? lastSensorTimestamp;
  final double? temperature;
  final double? ph;
  final double? current;
  final double? dissolvedOxygen;

  // Thresholds langsung di Pond
  final double currentMinTh;
  final double currentMaxTh;
  final double phMinTh;
  final double phMaxTh;
  final double temperatureMinTh;
  final double temperatureMaxTh;
  final double dissolvedOxygenMinTh;
  final double dissolvedOxygenMaxTh;

  // Feed langsung di Pond
  final double feedCapacityWeight;
  final double currentFeedWeight;
  final double dispenseWeight;

  PondModel({
    required this.id,
    required this.name,
    required this.status,
    required this.address,
    required this.lastActivityTimestamp,
    required this.data,
    required this.provinceId,
    required this.provinceName,
    required this.cityId,
    required this.cityName,
    this.lastSensorTimestamp,
    this.temperature,
    this.ph,
    this.current,
    this.dissolvedOxygen,
    required this.currentMinTh,
    required this.currentMaxTh,
    required this.phMinTh,
    required this.phMaxTh,
    required this.temperatureMinTh,
    required this.temperatureMaxTh,
    required this.dissolvedOxygenMinTh,
    required this.dissolvedOxygenMaxTh,
    required this.feedCapacityWeight,
    required this.currentFeedWeight,
    required this.dispenseWeight,
  });






  factory PondModel.fromJson(Map<String, dynamic> json) {
    return PondModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      status: json['status'] ?? 0,
      address: json['address'] ?? '',
      lastActivityTimestamp: json['last_activity_timestamp'] ?? 0,
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      provinceId: json['province_id'] ?? 0,
      provinceName: json['province_name'] ?? '',
      cityId: json['city_id'] ?? 0,
      cityName: json['city_name'] ?? '',
      lastSensorTimestamp: json['last_sensor_timestamp'] != null
          ? (json['last_sensor_timestamp'])
          : null,
      temperature: json['temperature'] != null
          ? (json['temperature'] as num).toDouble()
          : null,
      ph: json['ph'] != null ? (json['ph'] as num).toDouble() : null,
      current: json['current'] != null
          ? (json['current'] as num).toDouble()
          : null,
      dissolvedOxygen: json['dissolved_oxygen'] != null
          ? (json['dissolved_oxygen'] as num).toDouble()
          : null,

      // thresholds
      currentMinTh: (json['current_min_th'] ?? 0).toDouble(),
      currentMaxTh: (json['current_max_th'] ?? 0).toDouble(),
      phMinTh: (json['ph_min_th'] ?? 0).toDouble(),
      phMaxTh: (json['ph_max_th'] ?? 0).toDouble(),
      temperatureMinTh: (json['temperature_min_th'] ?? 0).toDouble(),
      temperatureMaxTh: (json['temperature_max_th'] ?? 0).toDouble(),
      dissolvedOxygenMinTh: (json['dissolved_oxygen_min_th'] ?? 0).toDouble(),
      dissolvedOxygenMaxTh: (json['dissolved_oxygen_max_th'] ?? 0).toDouble(),

      // feed
      feedCapacityWeight: (json['feed_capacity_weight'] ?? 0).toDouble(),
      currentFeedWeight: (json['current_feed_weight'] ?? 0).toDouble(),
      dispenseWeight: (json['dispense_weight'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "status": status,
      "address": address,
      "last_activity_timestamp": lastActivityTimestamp,
      "data": data,
      "province_id": provinceId,
      "province_name": provinceName,
      "city_id": cityId,
      "city_name": cityName,
      "last_sensor_timestamp": lastSensorTimestamp,
      "temperature": temperature,
      "ph": ph,
      "current": current,
      "current_min_th": currentMinTh,
      "current_max_th": currentMaxTh,
      "ph_min_th": phMinTh,
      "ph_max_th": phMaxTh,
      "temperature_min_th": temperatureMinTh,
      "temperature_max_th": temperatureMaxTh,
      "feed_capacity_weight": feedCapacityWeight,
      "current_feed_weight": currentFeedWeight,
      "dispense_weight": dispenseWeight,
    };
  }
}
