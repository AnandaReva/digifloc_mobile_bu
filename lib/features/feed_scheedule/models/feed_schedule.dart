//lib/features/feed_scheedule/models/schedule.dart


class FeedSchedule {
  final int id;
  final String schedule;
  final double scheduleFeedWeight;
  final String description;

  FeedSchedule({
    required this.id,
    required this.schedule,
    required this.scheduleFeedWeight,
    required this.description,
  });

  factory FeedSchedule.fromJson(Map<String, dynamic> json) {
    return FeedSchedule(
      id: json['id'],
      schedule: json['schedule'] ?? "",
      scheduleFeedWeight: (json['schedule_feed_weight'] ?? 0).toDouble(),
      description: json['description'] ?? "Tidak ada deskripsi",
    );
  }
}
