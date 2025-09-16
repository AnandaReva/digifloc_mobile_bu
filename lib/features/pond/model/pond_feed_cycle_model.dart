class PondFeedCycleModel {
  final DateTime? startDate;
  final DateTime? endDate;

  PondFeedCycleModel({
    this.startDate,
    this.endDate,
  });

  factory PondFeedCycleModel.fromJson(Map<String, dynamic> json) {
    return PondFeedCycleModel(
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

  PondFeedCycleModel copyWith({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return PondFeedCycleModel(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
