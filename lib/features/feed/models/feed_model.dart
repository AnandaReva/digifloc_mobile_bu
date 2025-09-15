class FeedModel {
  final int id;
  final String name;
  final double currentWeight;
  final double capacity;

  FeedModel({
    required this.id,
    required this.name,
    required this.currentWeight,
    required this.capacity,
  });

  factory FeedModel.fromJson(Map<String, dynamic> json) {
    return FeedModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      currentWeight: (json['current_feed_weight'] ?? 0).toDouble(),
      capacity: (json['feed_capacity'] ?? 0).toDouble(),
    );
  }
}
