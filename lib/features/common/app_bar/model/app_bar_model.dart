class AppBarModel {
  final String fullName;
  final String role;
  final int notificationCount;
  final String appVersion;

  AppBarModel({
    required this.fullName,
    required this.role,
    required this.notificationCount,
    required this.appVersion,
  });

  // Factory untuk buat instance dari JSON user_data
  factory AppBarModel.fromJson(Map<String, dynamic> json, {int notificationCount = 0, required String appVersion}) {
    return AppBarModel(
      fullName: json['full_name'] ?? 'Unknown',
      role: json['role'] ?? 'Unknown',
      notificationCount: notificationCount,
      appVersion: appVersion,
    );
  }

  // CopyWith supaya mudah update sebagian field
  AppBarModel copyWith({
    String? fullName,
    String? role,
    int? notificationCount,
    String? appVersion,
  }) {
    return AppBarModel(
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      notificationCount: notificationCount ?? this.notificationCount,
      appVersion: appVersion ?? this.appVersion,
    );
  }
}
