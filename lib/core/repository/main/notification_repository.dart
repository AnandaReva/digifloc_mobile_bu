// lib/core/repository/main/notification_repository.dart

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

class NotificationRepository {
  final ApiMainService api;

  NotificationRepository(this.api);

  Future<Map<String, dynamic>> getUserNotificationCount() async {
    Logger.debug("[NotificationRepository] - getUserNotificationCount", "START");
    Logger.debug(
      "[NotificationRepository] - getUserNotificationCount", 
      "Parameters: {}"
    );

    try {
      final result = await api.process(
        processName: "get_user_notification_count",
        params: {},
      );

      Logger.debug(
        "[NotificationRepository] - getUserNotificationCount", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[NotificationRepository] - getUserNotificationCount", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[NotificationRepository] - getUserNotificationCount", "Exception: $e");
      Logger.error("[NotificationRepository] - getUserNotificationCount", "Stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserNotificationList({
    required int pageNumber,
    required int pageSize,
    String sortType = "desc",
  }) async {
    Logger.debug("[NotificationRepository] - getUserNotificationList", "START");
    Logger.debug(
      "[NotificationRepository] - getUserNotificationList", 
      "Parameters - pageNumber: $pageNumber (type: ${pageNumber.runtimeType}), pageSize: $pageSize (type: ${pageSize.runtimeType}), sortType: '$sortType' (type: ${sortType.runtimeType})"
    );

    try {
      final result = await api.process(
        processName: "get_user_notification_list",
        params: {
          "page_number": pageNumber,
          "page_size": pageSize,
          "sort_type": sortType,
        },
      );

      Logger.debug(
        "[NotificationRepository] - getUserNotificationList", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[NotificationRepository] - getUserNotificationList", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[NotificationRepository] - getUserNotificationList", "Exception: $e");
      Logger.error("[NotificationRepository] - getUserNotificationList", "Stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteUserNotification(
    int notificationId,
  ) async {
    Logger.debug("[NotificationRepository] - deleteUserNotification", "START");
    Logger.debug(
      "[NotificationRepository] - deleteUserNotification", 
      "Parameters - notificationId: $notificationId (type: ${notificationId.runtimeType})"
    );

    try {
      final result = await api.process(
        processName: "delete_user_notification_data",
        params: {"notification_id": notificationId},
      );

      Logger.debug(
        "[NotificationRepository] - deleteUserNotification", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[NotificationRepository] - deleteUserNotification", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[NotificationRepository] - deleteUserNotification", "Exception: $e");
      Logger.error("[NotificationRepository] - deleteUserNotification", "Stack trace: $stackTrace");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteAllUserNotifications() async {
    Logger.debug("[NotificationRepository] - deleteAllUserNotifications", "START");
    Logger.debug(
      "[NotificationRepository] - deleteAllUserNotifications", 
      "Parameters: {}"
    );

    try {
      final result = await api.process(
        processName: "delete_all_user_notification_data",
        params: {},
      );

      Logger.debug(
        "[NotificationRepository] - deleteAllUserNotifications", 
        "API Response received - error_code: ${result['error_code']}, payload type: ${result['payload']?.runtimeType}"
      );
      Logger.debug("[NotificationRepository] - deleteAllUserNotifications", "END");

      return result;
    } catch (e, stackTrace) {
      Logger.error("[NotificationRepository] - deleteAllUserNotifications", "Exception: $e");
      Logger.error("[NotificationRepository] - deleteAllUserNotifications", "Stack trace: $stackTrace");
      rethrow;
    }
  }
}