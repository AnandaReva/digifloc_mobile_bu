class NotificationListModel {
  final int id;
  final String title;
  final String message;
  final String? createdAt;
  final String? status;

  NotificationListModel({
    required this.id,
    required this.title,
    required this.message,
    this.createdAt,
    this.status,
  });

  factory NotificationListModel.fromJson(Map<String, dynamic> json) {
    return NotificationListModel(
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
