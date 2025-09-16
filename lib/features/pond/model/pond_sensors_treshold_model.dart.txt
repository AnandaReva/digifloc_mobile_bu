class PondSensorsTresholdModel {
  final double currentMin;
  final double currentMax;
  final double phMin;
  final double phMax;
  final double temperatureMin;
  final double temperatureMax;

  PondSensorsTresholdModel({
    required this.currentMin,
    required this.currentMax,
    required this.phMin,
    required this.phMax,
    required this.temperatureMin,
    required this.temperatureMax,
  });

  factory PondSensorsTresholdModel.fromJson(Map<String, dynamic> json) {
    return PondSensorsTresholdModel(
      currentMin: (json['current_min_th'] ?? 0).toDouble(),
      currentMax: (json['current_max_th'] ?? 0).toDouble(),
      phMin: (json['ph_min_th'] ?? 0).toDouble(),
      phMax: (json['ph_max_th'] ?? 0).toDouble(),
      temperatureMin: (json['temperature_min_th'] ?? 0).toDouble(),
      temperatureMax: (json['temperature_max_th'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_min_th': currentMin,
      'current_max_th': currentMax,
      'ph_min_th': phMin,
      'ph_max_th': phMax,
      'temperature_min_th': temperatureMin,
      'temperature_max_th': temperatureMax,
    };
  }
}
