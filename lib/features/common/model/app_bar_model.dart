class AppBarModel {
  final String fullName;
  final String role;
  final int unreadNotificationCount;
  final String appVersion;

  AppBarModel({
    required this.fullName,
    required this.role,
    required this.unreadNotificationCount,
    required this.appVersion,
  });

  // Factory untuk buat instance dari JSON user_data
  factory AppBarModel.fromJson(Map<String, dynamic> json, {int unreadNotificationCount = 0, required String appVersion}) {
    return AppBarModel(
      fullName: json['full_name'] ?? 'Unknown',
      role: json['role'] ?? 'Unknown',
      unreadNotificationCount: unreadNotificationCount,
      appVersion: appVersion,
    );
  }

  // CopyWith supaya mudah update sebagian field
  AppBarModel copyWith({
    String? fullName,
    String? role,
    int? unreadNotificationCount,
    String? appVersion,
  }) {
    return AppBarModel(
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      unreadNotificationCount: unreadNotificationCount ?? this.unreadNotificationCount,
      appVersion: appVersion ?? this.appVersion,
    );
  }
}
