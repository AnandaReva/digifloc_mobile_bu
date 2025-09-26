import 'dart:async';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/repository/main/notification_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/notification/logic/notification_delete_data_logic.dart';
import 'package:digifloc_mobile_service/features/common/model/notification_list_model.dart';
import 'package:digifloc_mobile_service/features/common/model/notification_model.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationListLogic extends ChangeNotifier {
  final className = "[NotificationListLogic]";

  final repo = NotificationRepository(ApiMainService());
  final deleteLogic = NotificationDeleteDataLogic();


  NotificationListModel state = NotificationListModel();

  bool isInitialized = false;

  bool isDispossed = false;

  Timer? _notificationTimer;

  BuildContext? _currentContext;

  // ================= Callbacks =================
  final Function() onNavigateToPondList;

  NotificationListLogic({
    required this.onNavigateToPondList,
  });

  void safeNotifyListeners() {
    if (isDispossed) {
      Logger.debug(
        "$className - safeNotifyListeners",
        "Instance disposed, skipping notifyListeners",
      );
      return;
    }
    try {
      notifyListeners();
      Logger.debug(
        "$className - safeNotifyListeners",
        "Listeners notified successfully",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className - safeNotifyListeners",
        "Error notifying listeners: $e\nStackTrace: $stackTrace",
      );
    }
  }

  Future<void> init() async {
    Logger.debug(className, " - init", "START");
    if (isInitialized) {
      Logger.debug(className, " - init", "Already initialized, skipping");
      return;
    }

    isInitialized = true;

    Logger.debug(className, " - init", "Initializing notification logic");
    await _searchNotificationList();
    startPoolingNewNotifications();
    Logger.debug(className, " - init", "END - Initialization completed");
  }

  void toPondList() {
    Logger.debug(className, " - toPondList", "START");
    Logger.info(className, " - toPondList", "Navigating to pond-list screen");
    onNavigateToPondList();
    Logger.debug(className, " - toPondList", "END - Navigation completed");
  }

  @override
  void dispose() {
    Logger.debug(className, " - dispose", "START");
    _notificationTimer?.cancel();
    Logger.debug(className, " - dispose", "Notification timer cancelled");
    super.dispose();
    Logger.debug(className, " - dispose", "END - Disposed successfully");
  }

  /*===========================================  */

  void resetScroll() {
    Logger.debug(className, " - resetScroll", "START");
    state = state.copyWith(
      notifications: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    Logger.debug(
      className,
      " - resetScroll",
      "Reset scroll state: notifications=0, lastFetchedPage=0, currentPage=1, totalPages=0",
    );
    safeNotifyListeners();
    Logger.debug(className, " - resetScroll", "END - Listeners notified");
  }

  Future<void> _searchNotificationList() async {
    Logger.debug(className, " - _searchNotificationList", "START");
    resetScroll();
    await loadMoreNotifications();
    Logger.debug(
      className,
      " - _searchNotificationList",
      "END - Search completed",
    );
  }

  Future<void> loadMoreNotifications() async {
    Logger.debug(className, " - loadMoreNotifications", "START");

    if (state.isFetchingNotifications) {
      Logger.debug(
        className,
        " - loadMoreNotifications",
        "Already fetching notifications, skipping",
      );
      return;
    }

    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages) {
      Logger.debug(
        className,
        " - loadMoreNotifications",
        "Reached last page (${state.lastFetchedPage}/$state.totalPages), skipping",
      );
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    Logger.debug(
      className,
      " - loadMoreNotifications",
      "Loading page: $nextPage",
    );

    final success = await _getNotificationList(nextPage);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage);
      Logger.debug(
        className,
        " - loadMoreNotifications",
        "Successfully loaded page $nextPage",
      );
    } else {
      Logger.warning(
        className,
        " - loadMoreNotifications",
        "Failed to load page $nextPage",
      );
    }

    Logger.debug(className, " - loadMoreNotifications", "END");
  }

  Future<bool> _getNotificationList(int pageNumber) async {
    Logger.debug(
      className,
      " - _getNotificationList",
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
          className,
          " - _getNotificationList",
          "ErrorCode: $errorCode",
        );
        showPopup(status: "error", title:  "Gagal Mendapatkan daftar Notifikasi", message:  "Terjadi kesalahan saat mengambil data notifikasi", );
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
        className,
        " - _getNotificationList",
        "State updated: ${updatedList.length} items",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error(className, " - _getNotificationList", "Exception: $e");
      Logger.error(
        className,
        " - _getNotificationList",
        "Stack trace: $stackTrace",
      );
            showPopup(status: "error", title:  "Gagal Mendapatkan daftar Notifikasi", message:  "Terjadi kesalahan saat mengambil data notifikasi", );
      return false;
    } finally {
      state = state.copyWith(isFetchingNotifications: false);
      safeNotifyListeners();
      Logger.debug(className, " - _getNotificationList", "END");
    }
  }

  /// ================== POOLING UNTUK UPDATE DATA BARU ================== //
  void startPoolingNewNotifications() {
    Logger.debug(className, " - startPoolingNewNotifications", "START");
    _notificationTimer?.cancel();
    Logger.debug(
      className,
      " - startPoolingNewNotifications",
      "Previous timer cancelled",
    );

    _notificationTimer = Timer.periodic(
      AppConstants.notificationListInterval,
      (_) async => await updateNotificationListSilently(),
    );

    Logger.debug(
      className,
      " - startPoolingNewNotifications",
      "New timer started with interval: ${AppConstants.notificationListInterval} seconds",
    );
    Logger.debug(className, " - startPoolingNewNotifications", "END");
  }

  Future<void> updateNotificationListSilently() async {
    Logger.debug(
      className,
      " - updateNotificationListSilently",
      "START - Silent update triggered",
    );

    try {
      Logger.debug(
        className,
        " - updateNotificationListSilently",
        "Calling repository for page 1",
      );
      final response = await repo.getUserNotificationList(
        pageNumber: 1,
        pageSize: state.pageSize,
      );

      Logger.debug(
        className,
        " - updateNotificationListSilently",
        "Repository response received",
      );

      final payload = response["payload"];
      final errorCode = response["error_code"];
      if (errorCode != "000") {
        Logger.error(
          className,
          " - updateNotificationListSilently",
          "ErrorCode: $errorCode",
        );
              showPopup(status: "error", title:  "Gagal Mendapatkan daftar Notifikasi", message:  "Terjadi kesalahan saat mengambil data notifikasi", );
        return;
      }

      final List list = payload["notification_list"] ?? [];
      Logger.debug(
        className,
        " - updateNotificationListSilently",
        "Received ${list.length} notifications from API",
      );

      final latest = NotificationListModel.fromJsonList(list);
      Logger.debug(
        className,
        " - updateNotificationListSilently",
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
            className,
            " - updateNotificationListSilently",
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
            className,
            " - updateNotificationListSilently",
            "Updated notification: ID ${notif.id}",
          );
        }
      }

      Logger.debug(
        className,
        " - updateNotificationListSilently",
        "Update summary: $newCount new, $updatedCount updated, total: ${updatedList.length}",
      );

      state = state.copyWith(notifications: updatedList);
      safeNotifyListeners();

      Logger.debug(
        className,
        " - updateNotificationListSilently",
        "State updated and listeners notified",
      );
    } catch (e, stackTrace) {
      Logger.error(
        className,
        " - updateNotificationListSilently",
        "Exception during silent update: $e",
      );
      Logger.error(
        className,
        " - updateNotificationListSilently",
        "Stack trace: $stackTrace",
      );
    } finally {
      Logger.debug(className, " - updateNotificationListSilently", "END");
    }
  }

  Future<bool> deleteUserNotification(int notificationIdParam) async {
    Logger.debug(
      className,
      " - deleteUserNotification",
      "START - Notification ID: $notificationIdParam",
    );
    Logger.debug(
      className,
      " - deleteUserNotification",
      "Current notifications count: ${state.notifications.length}, Total data: ${state.totalData}",
    );

    final result = await deleteLogic.deleteUserNotification(
      notificationId: notificationIdParam,
      notifications: state.notifications,
      totalData: state.totalData,
      onUpdateList: (updatedList) {
        Logger.debug(
          className,
          " - deleteUserNotification",
          "onUpdateList callback - New list count: ${updatedList.length}",
        );
        state = state.copyWith(notifications: updatedList);
        safeNotifyListeners();
      },
      onError: (code, message) {
        Logger.error(
          className,
          " - deleteUserNotification",
          "Delete error - Code: $code, Message: $message",
        );
        showPopup( status: "error", title: "Gagal menghapus Notifikasi", message: "Terjadi kesalahan sat menghapus notifikasi");
      },
      onUpdateTotalData: (newTotal) {
        showPopup(status: "success", title: "Berhasil Memghapus Notifikasi", message: "");

        Logger.debug(
          className,
          " - deleteUserNotification",
          "onUpdateTotalData callback - New total: $newTotal",
        );
        state = state.copyWith(totalData: newTotal);
        safeNotifyListeners();
      },
    );

    Logger.debug(
      className,
      " - deleteUserNotification",
      "END - Result: $result",
    );
    return result;
  }

  void showPopup({
    required String status,
    required String title,
    required String message,
  }) {
    Logger.debug(
      "$className - showPopup",
      "Called with status: $status, title: $title",
    );

    if (_currentContext == null) {
      Logger.warning(
        "$className - showPopup",
        "Context is null, cannot show popup",
      );
      return;
    }

    try {
      _currentContext!.read<PopupInfoLogic>().show(
        status: status,
        title: title,
        message: message,
      );
      Logger.info("$className - showPopup", "Popup shown successfully");
    } catch (e, stackTrace) {
      Logger.error(
        "$className - showPopup",
        "Error showing popup: $e\nStackTrace: $stackTrace",
      );
    }
  }

  void showConfirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String confirmText = "Ya",
    VoidCallback? onCancel,
  }) {
    Logger.debug(
      "$className - showConfirm",
      "Called with title: $title, confirmText: $confirmText",
    );

    if (_currentContext == null) {
      Logger.warning(
        "$className - showConfirm",
        "Context is null, cannot show confirm dialog",
      );
      return;
    }

    try {
      _currentContext!.read<PopupConfirmLogic>().show(
        title: title,
        message: message,
        onConfirm: onConfirm,
        confirmText: confirmText,
        onCancel: onCancel,
      );
      Logger.info(
        "$className - showConfirm",
        "Confirm dialog shown successfully",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className - showConfirm",
        "Error showing confirm dialog: $e\nStackTrace: $stackTrace",
      );
    }
  }

}
