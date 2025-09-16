class PondFeedModel {

  final double currentWeight;
  final double capacity;
  final double dispenseWeight; 
  PondFeedModel({
    required this.currentWeight,
    required this.capacity,
    required this.dispenseWeight,
  });

  factory PondFeedModel.fromJson(Map<String, dynamic> json) {
    return PondFeedModel(
      currentWeight: (json['current_feed_weight'] ?? 0).toDouble(),
      capacity: (json['feed_capacity'] ?? 0).toDouble(),
      dispenseWeight: (json['dispense_weight'] ?? 0).toDouble(),
    );
  }
}
