class NotificationModel {
  final int id;
  final String type;
  final String title;
  final String message;
  final int? timestamp;
  final int? status;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.timestamp,
    this.status,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json["id"] ?? 0,
      type: json["type"] ?? "system",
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
      "type" : type,
      "title": title,
      "message": message,
      "timestamp": timestamp,
      "st": status,
    };
  }
}
/*  Raw Response: {"error_code":"000000","error_message":"","payload":{"notification_list":[{"id":171,"type":"alert","title":"⚠️ Suhu Air Tidak Aman","message":"Suhu air saat ini 33.06°C. Jagalah suhu antara 28.0°C – 32.0°C untuk pertumbuhan optimal.","timestamp":1756961415,"read_timestamp":0,"sent_timestamp":0,"st":2},{"id":166,"type":"alert","title":"⚠️ Suhu Air Tidak Aman","message":"Suhu air saat ini 33.06°C. Jagalah suhu antara 28.0°C – 32.0°C untuk pertumbuhan optimal.","timestamp":1756961405,"read_timestamp":0,"sent_timestamp":0,"st":2},{"id":160,"type":"alert","title":"⚠️ Suhu Air Tidak Aman","message":"Suhu air saat ini 33.12°C. Jagalah suhu antara 28.0°C – 32.0°C untuk pertumbuhan optimal.","timestamp":1756961395,"read_timestamp":0,"sent_timestamp":0,"st":2},{"id":156,"type":"alert","title":"⚠️ Suhu Air Tidak Aman","message":"Suhu air saat ini 33.06°C. Jagalah suhu antara 28.0°C – 32.0°C un
I/flutter ( 3273): [2025-09-17 12:00:33.232] - DigiFloc - INFO - 0.6.21 - [ApiService] - post - ✅ Success, ErrorCode: 000000 -  */