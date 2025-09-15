class PondActivityModel {
  final int id;
  final String type;
  final String description;
  final int timestamp;

  PondActivityModel({
    required this.id,
    required this.type,
    required this.description,
    required this.timestamp,
  });

  factory PondActivityModel.fromJson(Map<String, dynamic> json) {
    return PondActivityModel(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      description: json['description'] ?? '',
      timestamp: json['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "type": type,
      "description": description,
      "timestamp": timestamp,
    };
  }
}
