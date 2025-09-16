/// =================== NotificationModel ===================
class NotificationModel {
  final int id;
  final String title;
  final String message;
  final String? createdAt;
  final String? status;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.createdAt,
    this.status,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json["id"] ?? 0,
      title: json["title"] ?? "",
      message: json["message"] ?? "",
      createdAt: json["created_at"],
      status: json["st"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "message": message,
      "created_at": createdAt,
      "st": status,
    };
  }
}