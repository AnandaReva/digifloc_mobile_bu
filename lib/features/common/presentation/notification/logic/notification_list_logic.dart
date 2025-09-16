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
import 'package:go_router/go_router.dart';

class NotificationListLogic extends ChangeNotifier {
  final repo = NotificationRepository(ApiMainService());
  final deleteLogic = NotificationDeleteDataLogic();

  PopupInfoModel popupInfo = PopupInfoModel();

  NotificationListModel state = NotificationListModel();

  bool isInitialized = false;
  Timer? _notificationTimer;

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  Future<void> init() async {
    if (isInitialized) return;
    isInitialized = true;

    Logger.debug("NotificationListLogic", "Initializing...");
    await _searchNotificationList();
    startPoolingNewNotifications();
  }

 void toPondList(BuildContext context) {
    Logger.debug("[NotificationListLogic] - toPondList", "START");
    context.pop('/pond-list');
    Logger.info("[NotificationListLogic] - toPondList", "Navigating to pond-list screen");
    Logger.debug("[NotificationListLogic] - toPondList", "END");
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  /*===========================================  */

  void resetScroll() {
    state = state.copyWith(
      notifications: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    safeNotifyListeners();
  }

  Future<void> _searchNotificationList() async {
    resetScroll();
    await loadMorenotifications();
  }

  Future<void> loadMorenotifications() async {
    if (state.isFetchingNotifications ||
        (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages)) {
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    final success = await _getNotificationList(nextPage);
    if (success) state = state.copyWith(lastFetchedPage: nextPage);
  }

  Future<bool> _getNotificationList(int pageNumber) async {
    state = state.copyWith(isFetchingNotifications: true);
    safeNotifyListeners();

    try {
      final response = await repo.getUserNotificationList(
        pageNumber: pageNumber,
        pageSize: state.pageSize,
      );

      if (response["success"] != true) {
        showPopup(
          "error",
          "Gagal",
          response["error_message"] ?? "Gagal mengambil data notifikasi",
        );
        return false;
      }

      final payload = response["payload"];
      if (payload?["status"] != "success") {
        showPopup("error", "Gagal", "Gagal mengambil data notifikasi");
        return false;
      }

      final totalData = payload["total_data"] ?? state.totalData;
      final List list = payload["notification_list"] ?? [];

      final newNotifications = NotificationListModel.fromJsonList(list);

      final updatedList = List<NotificationModel>.from(state.notifications)
        ..addAll(
          newNotifications.where(
            (n) => !state.notifications.any((d) => d.id == n.id),
          ),
        );

      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        notifications: updatedList,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
      );

      return true;
    } catch (e) {
      Logger.debug("_getNotificationList", "Exception: $e");
      showPopup("error", "Kesalahan", "Gagal mengambil data notifikasi");
      return false;
    } finally {
      state = state.copyWith(isFetchingNotifications: false);
      safeNotifyListeners();
    }
  }

  /// ================== POOLING UNTUK UPDATE DATA BARU ================== //
  void startPoolingNewNotifications() {
    _notificationTimer?.cancel();
    _notificationTimer = Timer.periodic(
      Duration(seconds: AppConstants.notificationListInterval),
      (_) async => await updateNotificationListSilently(),
    );
  }

  Future<void> updateNotificationListSilently() async {
    try {
      final response = await repo.getUserNotificationList(
        pageNumber: 1,
        pageSize: state.pageSize,
      );

      if (response["success"] != true) return;

      final payload = response["payload"];
      if (payload?["status"] != "success") return;

      final List list = payload["notification_list"] ?? [];
      final latest = NotificationListModel.fromJsonList(list);

      final updatedList = List<NotificationModel>.from(state.notifications);

      for (var notif in latest) {
        final index = updatedList.indexWhere((d) => d.id == notif.id);
        if (index == -1) {
          updatedList.insert(0, notif);
        } else {
          final existing = updatedList[index];
          updatedList[index] = NotificationModel(
            id: notif.id,
            title: notif.title,
            message: notif.message,
            timestamp: notif.timestamp,
            status: existing.status ?? notif.status,
          );
        }
      }

      state = state.copyWith(notifications: updatedList);
      safeNotifyListeners();
    } catch (e) {
      Logger.debug("_updateNotificationListSilently", "Exception: $e");
    }
  }

Future<bool> deleteUserNotification(int notificationIdParam) async {
  return await deleteLogic.deleteUserNotification(
    notificationId: notificationIdParam,
    notifications: state.notifications, // sekarang List<NotificationModel>
    totalData: state.totalData,
    onUpdateList: (updatedList) {
      // updatedList tipe List<NotificationModel>
      state = state.copyWith(notifications: updatedList);
      safeNotifyListeners();
    },
    onError: (code, message) {
      showPopup("error", "Gagal", message);
    },
    onUpdateTotalData: (newTotal) {
      state = state.copyWith(totalData: newTotal);
      safeNotifyListeners();
    },
  );
}


  void showPopup(String status, String title, String message) {
    Logger.error("NotificationListLogic", "Error [$status] $title: $message");
    popupInfo = PopupInfoModel(
      status: status,
      errorTitle: title,
      errorMessage: message,
      visible: true,
    );
    safeNotifyListeners();
  }

  void hidePopup() {
    popupInfo = popupInfo.copyWith(visible: false);
    safeNotifyListeners();
  }
}
