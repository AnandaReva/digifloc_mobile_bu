import 'dart:async';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/repository/main/notification_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/notification/logic/notification_delete_data_logic.dart';
import 'package:digifloc_mobile_service/features/common/model/notification_list_model.dart';
import 'package:digifloc_mobile_service/features/common/model/notification_model.dart';
import 'package:digifloc_mobile_service/features/common/model/popup_info_model.dart';
import 'package:flutter/material.dart';

class NotificationListLogic extends ChangeNotifier {
  final repo = NotificationRepository(ApiMainService());
  final deleteLogic = NotificationDeleteDataLogic();

  PopupInfoModel popupInfo = PopupInfoModel();

  NotificationListModel state = NotificationListModel();

  bool isInitialized = false;
  Timer? _notificationTimer;

  // ================= Callbacks =================
  final Function() onNavigateToPondList;
  final Function(String status, String title, String message) onShowPopup;

  NotificationListLogic({
    required this.onNavigateToPondList,
    required this.onShowPopup,
  });

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  Future<void> init() async {
    Logger.debug("[NotificationListLogic] - init", "START");
    if (isInitialized) {
      Logger.debug(
        "[NotificationListLogic] - init",
        "Already initialized, skipping",
      );
      return;
    }

    isInitialized = true;

    Logger.debug(
      "[NotificationListLogic] - init",
      "Initializing notification logic",
    );
    await _searchNotificationList();
    startPoolingNewNotifications();
    Logger.debug(
      "[NotificationListLogic] - init",
      "END - Initialization completed",
    );
  }

  void toPondList() {
    Logger.debug("[NotificationListLogic] - toPondList", "START");
    Logger.info(
      "[NotificationListLogic] - toPondList",
      "Navigating to pond-list screen",
    );
    onNavigateToPondList();
    Logger.debug(
      "[NotificationListLogic] - toPondList",
      "END - Navigation completed",
    );
  }

  @override
  void dispose() {
    Logger.debug("[NotificationListLogic] - dispose", "START");
    _notificationTimer?.cancel();
    Logger.debug(
      "[NotificationListLogic] - dispose",
      "Notification timer cancelled",
    );
    super.dispose();
    Logger.debug(
      "[NotificationListLogic] - dispose",
      "END - Disposed successfully",
    );
  }

  /*===========================================  */

  void resetScroll() {
    Logger.debug("[NotificationListLogic] - resetScroll", "START");
    state = state.copyWith(
      notifications: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    Logger.debug(
      "[NotificationListLogic] - resetScroll",
      "Reset scroll state: notifications=0, lastFetchedPage=0, currentPage=1, totalPages=0",
    );
    safeNotifyListeners();
    Logger.debug(
      "[NotificationListLogic] - resetScroll",
      "END - Listeners notified",
    );
  }

  Future<void> _searchNotificationList() async {
    Logger.debug("[NotificationListLogic] - _searchNotificationList", "START");
    resetScroll();
    await loadMoreNotifications();
    Logger.debug(
      "[NotificationListLogic] - _searchNotificationList",
      "END - Search completed",
    );
  }

  Future<void> loadMoreNotifications() async {
    Logger.debug("[NotificationListLogic] - loadMoreNotifications", "START");

    if (state.isFetchingNotifications) {
      Logger.debug(
        "[NotificationListLogic] - loadMoreNotifications",
        "Already fetching notifications, skipping",
      );
      return;
    }

    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages) {
      Logger.debug(
        "[NotificationListLogic] - loadMoreNotifications",
        "Reached last page (${state.lastFetchedPage}/$state.totalPages), skipping",
      );
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    Logger.debug(
      "[NotificationListLogic] - loadMoreNotifications",
      "Loading page: $nextPage",
    );

    final success = await _getNotificationList(nextPage);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage);
      Logger.debug(
        "[NotificationListLogic] - loadMoreNotifications",
        "Successfully loaded page $nextPage",
      );
    } else {
      Logger.warning(
        "[NotificationListLogic] - loadMoreNotifications",
        "Failed to load page $nextPage",
      );
    }

    Logger.debug("[NotificationListLogic] - loadMoreNotifications", "END");
  }

  Future<bool> _getNotificationList(int pageNumber) async {
    Logger.debug(
      "[NotificationListLogic] - _getNotificationList",
      "START - Page: $pageNumber",
    );

    state = state.copyWith(isFetchingNotifications: true);
    safeNotifyListeners();

    try {
      final response = await repo.getUserNotificationList(
        pageNumber: pageNumber,
        pageSize: state.pageSize,
      );

      final errorCode = response["error_code"];
      if (errorCode != "000") {
        Logger.error(
          "[NotificationListLogic] - _getNotificationList",
          "ErrorCode: $errorCode",
        );
        showPopup("error", "Gagal", "Gagal mengambil data notifikasi");
        return false;
      }

      final payload = response["payload"];
      final totalData = payload["total_data"] ?? state.totalData;
      final List list = payload["notification_list"] ?? [];
      final totalPages =
          payload["total_page"] ?? (totalData / state.pageSize).ceil();

      final newNotifications = NotificationListModel.fromJsonList(list);

      final updatedList = List<NotificationModel>.from(state.notifications)
        ..addAll(
          newNotifications.where(
            (n) => !state.notifications.any((d) => d.id == n.id),
          ),
        );

      state = state.copyWith(
        notifications: updatedList,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
      );

      Logger.debug(
        "[NotificationListLogic] - _getNotificationList",
        "State updated: ${updatedList.length} items",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error(
        "[NotificationListLogic] - _getNotificationList",
        "Exception: $e",
      );
      Logger.error(
        "[NotificationListLogic] - _getNotificationList",
        "Stack trace: $stackTrace",
      );
      showPopup("error", "Kesalahan", "Gagal mengambil data notifikasi");
      return false;
    } finally {
      state = state.copyWith(isFetchingNotifications: false);
      safeNotifyListeners();
      Logger.debug("[NotificationListLogic] - _getNotificationList", "END");
    }
  }

  /// ================== POOLING UNTUK UPDATE DATA BARU ================== //
  void startPoolingNewNotifications() {
    Logger.debug(
      "[NotificationListLogic] - startPoolingNewNotifications",
      "START",
    );
    _notificationTimer?.cancel();
    Logger.debug(
      "[NotificationListLogic] - startPoolingNewNotifications",
      "Previous timer cancelled",
    );

    _notificationTimer = Timer.periodic(
      AppConstants.notificationListInterval,
      (_) async => await updateNotificationListSilently(),
    );

    Logger.debug(
      "[NotificationListLogic] - startPoolingNewNotifications",
      "New timer started with interval: ${AppConstants.notificationListInterval} seconds",
    );
    Logger.debug(
      "[NotificationListLogic] - startPoolingNewNotifications",
      "END",
    );
  }

  Future<void> updateNotificationListSilently() async {
    Logger.debug(
      "[NotificationListLogic] - updateNotificationListSilently",
      "START - Silent update triggered",
    );

    try {
      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Calling repository for page 1",
      );
      final response = await repo.getUserNotificationList(
        pageNumber: 1,
        pageSize: state.pageSize,
      );

      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Repository response received",
      );

      final payload = response["payload"];
      final errorCode = response["error_code"];
      if (errorCode != "000") {
        Logger.error(
          "[NotificationListLogic] - updateNotificationListSilently",
          "ErrorCode: $errorCode",
        );
        showPopup("error", "Gagal", "Gagal mengambil data notifikasi");
        return;
      }

      final List list = payload["notification_list"] ?? [];
      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Received ${list.length} notifications from API",
      );

      final latest = NotificationListModel.fromJsonList(list);
      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Parsed ${latest.length} notification models",
      );

      final updatedList = List<NotificationModel>.from(state.notifications);
      int newCount = 0;
      int updatedCount = 0;

      for (var notif in latest) {
        final index = updatedList.indexWhere((d) => d.id == notif.id);
        if (index == -1) {
          updatedList.insert(0, notif);
          newCount++;
          Logger.debug(
            "[NotificationListLogic] - updateNotificationListSilently",
            "Added new notification: ID ${notif.id}",
          );
        } else {
          final existing = updatedList[index];
          updatedList[index] = NotificationModel(
            id: notif.id,
            type: notif.type,
            title: notif.title,
            message: notif.message,
            timestamp: notif.timestamp,
            status: existing.status ?? notif.status,
          );
          updatedCount++;
          Logger.debug(
            "[NotificationListLogic] - updateNotificationListSilently",
            "Updated notification: ID ${notif.id}",
          );
        }
      }

      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Update summary: $newCount new, $updatedCount updated, total: ${updatedList.length}",
      );

      state = state.copyWith(notifications: updatedList);
      safeNotifyListeners();

      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "State updated and listeners notified",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Exception during silent update: $e",
      );
      Logger.error(
        "[NotificationListLogic] - updateNotificationListSilently",
        "Stack trace: $stackTrace",
      );
    } finally {
      Logger.debug(
        "[NotificationListLogic] - updateNotificationListSilently",
        "END",
      );
    }
  }

  Future<bool> deleteUserNotification(int notificationIdParam) async {
    Logger.debug(
      "[NotificationListLogic] - deleteUserNotification",
      "START - Notification ID: $notificationIdParam",
    );
    Logger.debug(
      "[NotificationListLogic] - deleteUserNotification",
      "Current notifications count: ${state.notifications.length}, Total data: ${state.totalData}",
    );

    final result = await deleteLogic.deleteUserNotification(
      notificationId: notificationIdParam,
      notifications: state.notifications,
      totalData: state.totalData,
      onUpdateList: (updatedList) {
        Logger.debug(
          "[NotificationListLogic] - deleteUserNotification",
          "onUpdateList callback - New list count: ${updatedList.length}",
        );
        state = state.copyWith(notifications: updatedList);
        safeNotifyListeners();
      },
      onError: (code, message) {
        Logger.error(
          "[NotificationListLogic] - deleteUserNotification",
          "Delete error - Code: $code, Message: $message",
        );
        showPopup("error", "Gagal", message);
      },
      onUpdateTotalData: (newTotal) {
        Logger.debug(
          "[NotificationListLogic] - deleteUserNotification",
          "onUpdateTotalData callback - New total: $newTotal",
        );
        state = state.copyWith(totalData: newTotal);
        safeNotifyListeners();
      },
    );

    Logger.debug(
      "[NotificationListLogic] - deleteUserNotification",
      "END - Result: $result",
    );
    return result;
  }

  void showPopup(String status, String title, String message) {
    Logger.debug(
      "[NotificationListLogic] - showPopup",
      "START - Status: $status, Title: $title",
    );
    Logger.error(
      "[NotificationListLogic] - showPopup",
      "Error [$status] $title: $message",
    );

    popupInfo = PopupInfoModel(
      status: status,
      errorTitle: title,
      errorMessage: message,
      visible: true,
    );

    safeNotifyListeners();
    onShowPopup(status, title, message);
    
    Logger.debug(
      "[NotificationListLogic] - showPopup",
      "END - Popup shown and listeners notified",
    );
  }

  void hidePopup() {
    Logger.debug("[NotificationListLogic] - hidePopup", "START");
    popupInfo = popupInfo.copyWith(visible: false);
    safeNotifyListeners();
    Logger.debug(
      "[NotificationListLogic] - hidePopup",
      "END - Popup hidden and listeners notified",
    );
  }
}