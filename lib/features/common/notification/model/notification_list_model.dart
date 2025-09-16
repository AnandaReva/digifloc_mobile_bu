

import 'package:digifloc_mobile_service/features/common/notification/model/notification_model.dart';

/// =================== NotificationListModel ===================
class NotificationListModel {
  final String sortType;
  final String orderBy;
  final int pageSize;
  final int currentPage;
  final int totalPages;
  final int totalData;
  final int lastFetchedPage;
  final bool isFetchingNotifications;
  final List<NotificationModel> notifications;

  NotificationListModel({
    this.sortType = "desc",
    this.orderBy = "timestamp",
    this.pageSize = 10,
    this.currentPage = 1,
    this.totalPages = 0,
    this.totalData = 0,
    this.lastFetchedPage = 0,
    this.isFetchingNotifications = false,
    this.notifications = const [],
  });

  NotificationListModel copyWith({
    String? sortType,
    String? orderBy,
    int? pageSize,
    int? currentPage,
    int? totalPages,
    int? totalData,
    int? lastFetchedPage,
    bool? isFetchingNotifications,
    List<NotificationModel>? notifications,
  }) {
    return NotificationListModel(
      sortType: sortType ?? this.sortType,
      orderBy: orderBy ?? this.orderBy,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalData: totalData ?? this.totalData,
      lastFetchedPage: lastFetchedPage ?? this.lastFetchedPage,
      isFetchingNotifications:
          isFetchingNotifications ?? this.isFetchingNotifications,
      notifications: notifications ?? this.notifications,
    );
  }

  /// Helper: convert JSON list ke list NotificationModel
  static List<NotificationModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
