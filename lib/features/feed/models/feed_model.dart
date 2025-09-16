class FeedModel {

  final double currentWeight;
  final double capacity;
  final double dispenseWeight; 
  FeedModel({
    required this.currentWeight,
    required this.capacity,
    required this.dispenseWeight,
  });

  factory FeedModel.fromJson(Map<String, dynamic> json) {
    return FeedModel(
      currentWeight: (json['current_feed_weight'] ?? 0).toDouble(),
      capacity: (json['feed_capacity'] ?? 0).toDouble(),
      dispenseWeight: (json['dispense_weight'] ?? 0).toDouble(),
    );
  }
}
