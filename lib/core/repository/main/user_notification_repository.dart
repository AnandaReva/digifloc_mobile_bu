// lib/core/repository/main/notification_repository.dart

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';

class UserNotificationRepository {
  final ApiMainService api;

  UserNotificationRepository(this.api);

  Future<Map<String, dynamic>> getUserNotificationCount() async {
    return await api.process(
      processName: "get_user_notification_count",
      params: {},
    );
  }

  Future<Map<String, dynamic>> getUserNotificationList({
    required int pageNumber,
    required int pageSize,
    String sortType = "desc", // default
  }) async {
    return await api.process(
      processName: "get_user_notification_list",
      params: {
        "page_number": pageNumber,
        "page_size": pageSize,
        "sort_type": sortType,
      },
    );
  }

  Future<Map<String, dynamic>> deleteUserNotification(
    int notificationId,
  ) async {
    return await api.process(
      processName: "delete_user_notification_data",
      params: {"notification_id": notificationId},
    );
  }

  Future<Map<String, dynamic>> deleteAllUserNotifications() async {
    return await api.process(
      processName: "delete_all_user_notification_data",
      params: {},
    );
  }
}
