

import 'package:digifloc_mobile_service/features/pond/model/pond_feed_model.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_sensors_treshold_model.dart';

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
  final int? lastSensorTimestamp;
  final double? temperature;
  final double? ph;
  final double? current;

  // ================== Komposisi ==================
  final PondSensorsTresholdModel sensorsThreshold;
  final PondFeedModel feed;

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
    required this.sensorsThreshold,
    required this.feed,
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
          ? (json['last_sensor_timestamp'] as num).toInt()
          : null,
      temperature: json['temperature'] != null
          ? (json['temperature'] as num).toDouble()
          : null,
      ph: json['ph'] != null ? (json['ph'] as num).toDouble() : null,
      current: json['current'] != null ? (json['current'] as num).toDouble() : null,
      sensorsThreshold: PondSensorsTresholdModel.fromJson(json),
      feed: PondFeedModel.fromJson({
        'current_feed_weight': json['current_feed_weight'],
        'feed_capacity': json['feed_capacity_weight'],
        'dispense_weight': json['dispense_weight'],
      }),
    );
  }
}
