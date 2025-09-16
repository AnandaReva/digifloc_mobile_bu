class NotificationModel {
  final int id;
  final String title;
  final String message;
  final int? timestamp;
  final int? status;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.timestamp,
    this.status,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json["id"] ?? 0,
      title: json["title"] ?? "",
      message: json["message"] ?? "",
      timestamp: json["timestamp"] is int
          ? json["timestamp"]
          : int.tryParse(json["timestamp"]?.toString() ?? ""),
      status: json["st"] is int
          ? json["st"]
          : int.tryParse(json["st"]?.toString() ?? ""),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "message": message,
      "timestamp": timestamp,
      "st": status,
    };
  }
}
