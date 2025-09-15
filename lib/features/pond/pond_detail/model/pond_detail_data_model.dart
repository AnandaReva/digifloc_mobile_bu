class PondDetailDataModel {
  final int id;
  final String name;
  final int status;
  final String address;
  final int lastTimestamp;
  final Map<String, dynamic> data;
  final int provinceId;
  final String provinceName;
  final int cityId;
  final String cityName;

  PondDetailDataModel({
    required this.id,
    required this.name,
    required this.status,
    required this.address,
    required this.lastTimestamp,
    required this.data,
    required this.provinceId,
    required this.provinceName,
    required this.cityId,
    required this.cityName,
  });

  factory PondDetailDataModel.fromJson(Map<String, dynamic> json) {
    return PondDetailDataModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      status: json['status'] ?? 0,
      address: json['address'] ?? '',
      lastTimestamp: json['last_timestamp'] ?? 0,
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      provinceId: json['province_id'] ?? 0,
      provinceName: json['province_name'] ?? '',
      cityId: json['city_id'] ?? 0,
      cityName: json['city_name'] ?? '',
    );
  }
}
