


/// =================== PondActivityModel ===================
class PondActivityModel {
  final int id;
  final int unitId;
  final int? actorId;
  final String? actorFullName;
  final String activity;
  final String description;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;
  final int timestamp;

  PondActivityModel({
    required this.id,
    required this.unitId,
    this.actorId,
    this.actorFullName,
    required this.activity,
    required this.description,
    this.before,
    this.after,
    required this.timestamp,
  });

  factory PondActivityModel.fromJson(Map<String, dynamic> json) {
    return PondActivityModel(
      id: json['id'],
      unitId: json['unit_id'],
      actorId: json['actor_id'],
      actorFullName: json['actor_full_name'],
      activity: json['activity'] ?? '',
      description: json['description'] ?? '',
      before: json['before'] != null
          ? Map<String, dynamic>.from(json['before'])
          : null,
      after: json['after'] != null
          ? Map<String, dynamic>.from(json['after'])
          : null,
      timestamp: json['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "unit_id": unitId,
      "actor_id": actorId,
      "actor_full_name": actorFullName,
      "activity": activity,
      "description": description,
      "before": before,
      "after": after,
      "timestamp": timestamp,
    };
  }
}
