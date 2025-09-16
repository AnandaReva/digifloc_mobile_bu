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

  // Thresholds langsung di Pond
  final double currentMinTh;
  final double currentMaxTh;
  final double phMinTh;
  final double phMaxTh;
  final double temperatureMinTh;
  final double temperatureMaxTh;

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
    required this.currentMinTh,
    required this.currentMaxTh,
    required this.phMinTh,
    required this.phMaxTh,
    required this.temperatureMinTh,
    required this.temperatureMaxTh,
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
          ? (json['last_sensor_timestamp'] as num).toInt()
          : null,
      temperature: json['temperature'] != null
          ? (json['temperature'] as num).toDouble()
          : null,
      ph: json['ph'] != null ? (json['ph'] as num).toDouble() : null,
      current: json['current'] != null ? (json['current'] as num).toDouble() : null,

      // thresholds
      currentMinTh: (json['current_min_th'] ?? 0).toDouble(),
      currentMaxTh: (json['current_max_th'] ?? 0).toDouble(),
      phMinTh: (json['ph_min_th'] ?? 0).toDouble(),
      phMaxTh: (json['ph_max_th'] ?? 0).toDouble(),
      temperatureMinTh: (json['temperature_min_th'] ?? 0).toDouble(),
      temperatureMaxTh: (json['temperature_max_th'] ?? 0).toDouble(),

      // feed
      feedCapacityWeight: (json['feed_capacity_weight'] ?? 0).toDouble(),
      currentFeedWeight: (json['current_feed_weight'] ?? 0).toDouble(),
      dispenseWeight: (json['dispense_weight'] ?? 0).toDouble(),
    );
  }
}
