class FeedCycleModel {
  final DateTime? startDate;
  final DateTime? endDate;

  FeedCycleModel({
    this.startDate,
    this.endDate,
  });

  factory FeedCycleModel.fromJson(Map<String, dynamic> json) {
    return FeedCycleModel(
      startDate: json['start_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['start_date'])
          : null,
      endDate: json['estimated_end_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['estimated_end_date'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "start_date": startDate?.millisecondsSinceEpoch,
      "estimated_end_date": endDate?.millisecondsSinceEpoch,
    };
  }

  FeedCycleModel copyWith({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return FeedCycleModel(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
