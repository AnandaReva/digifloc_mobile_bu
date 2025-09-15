import 'dart:async';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/repository/main/user_notification_repository.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/notification/model/notification_list_model.dart';
import 'package:flutter/material.dart';


class NotificationListLogic extends ChangeNotifier {
  final repo = UserNotificationRepository(ApiMainService());

  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingNotificationList = false;

  List<NotificationListModel> notifications = [];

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

  void toPondListPage() {
    final appRouter = AppRouter(isAuthenticated: true);
    appRouter.router.push('pond-list-page');
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  /*===========================================  */

  void resetScroll() {
    notifications.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  Future<void> _searchNotificationList() async {
    resetScroll();
    await loadMorenotifications();
  }

  Future<void> loadMorenotifications() async {
    if (isFetchingNotificationList ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }

    final nextPage = lastFetchedPage + 1;
    final success = await _getNotificationList(nextPage);
    if (success) lastFetchedPage = nextPage;
  }

  Future<bool> _getNotificationList(int pageNumber) async {
    isFetchingNotificationList = true;
    safeNotifyListeners();

    try {
      final response = await repo.getUserNotificationList(
        pageNumber: pageNumber,
        pageSize: pageSize,
      );

      if (response["success"] != true) {
        _handleProcessError(
          response["error_code"]?.toString() ?? "500",
          response["error_message"] ?? "Gagal mengambil data notifikasi",
        );
        return false;
      }

      final payload = response["payload"];
      if (payload?["status"] != "success") {
        _handleProcessError(payload?["error_code"], "Gagal mengambil data notifikasi");
        return false;
      }

      totalData = payload["total_data"];
      final List list = payload["notification_list"] ?? [];

      final newList = list.map((n) => NotificationListModel.fromJson(n)).toList();

      for (var notif in newList) {
        if (!notifications.any((d) => d.id == notif.id)) {
          notifications.add(notif);
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      Logger.debug("_getNotificationList", "Exception: $e");
      _handleProcessError("500", "Gagal mengambil data notifikasi");
      return false;
    } finally {
      isFetchingNotificationList = false;
      safeNotifyListeners();
    }
  }

  // ================== POOLING UNTUK UPDATE DATA BARU ================== //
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
        pageSize: pageSize,
      );

      if (response["success"] != true) return;

      final payload = response["payload"];
      if (payload?["status"] != "success") return;

      final List list = payload["notification_list"] ?? [];
      final latest = list.map((n) => NotificationListModel.fromJson(n)).toList();

      for (var notif in latest) {
        final index = notifications.indexWhere((d) => d.id == notif.id);
        if (index == -1) {
          notifications.insert(0, notif);
        } else {
          final existing = notifications[index];
          notifications[index] = NotificationListModel(
            id: notif.id,
            title: notif.title,
            message: notif.message,
            createdAt: notif.createdAt,
            status: existing.status ?? notif.status,
          );
        }
      }

      safeNotifyListeners();
    } catch (e) {
      Logger.debug("_updateNotificationListSilently", "Exception: $e");
    }
  }

  Future<bool> deleteUserNotification(int notificationIdParam) async {
    LoadingSpinnerLogic.show();
    safeNotifyListeners();

    final removedNotif = notifications.firstWhere(
      (item) => item.id == notificationIdParam,
      orElse: () => NotificationListModel(id: -1, title: "", message: ""),
    );

    notifications.removeWhere((item) => item.id == notificationIdParam);
    safeNotifyListeners();

    try {
      final response = await repo.deleteUserNotification(notificationIdParam);

      if (response["success"] != true) {
        if (removedNotif.id != -1) {
          notifications.insert(0, removedNotif);
          safeNotifyListeners();
        }
        _handleProcessError(
          response["error_code"]?.toString() ?? "500",
          response["error_message"] ?? "Gagal menghapus notifikasi",
        );
        return false;
      }

      final payload = response["payload"];
      if (payload == null || payload["status"] != "success") {
        if (removedNotif.id != -1) {
          notifications.insert(0, removedNotif);
          safeNotifyListeners();
        }
        _handleProcessError("500", "Gagal menghapus notifikasi");
        return false;
      }

      totalData = totalData - 1;
      Logger.debug(
        "_deleteUserNotification",
        "Notifikasi dengan ID $notificationIdParam berhasil dihapus",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error("_deleteUserNotification", "Exception: $e\n$stackTrace");
      if (removedNotif.id != -1) {
        notifications.insert(0, removedNotif);
        safeNotifyListeners();
      }
      _handleProcessError("500", "Gagal menghapus notifikasi");
      return false;
    } finally {
      LoadingSpinnerLogic.hide();
      safeNotifyListeners();
    }
  }

  void _handleProcessError(String? code, String message) {
    Logger.error("NotificationListLogic", "Error $code: $message");
  }
}
