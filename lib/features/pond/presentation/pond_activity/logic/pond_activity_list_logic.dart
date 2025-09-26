import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';

import 'package:digifloc_mobile_service/features/pond/model/pond_activity_list_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondActivityListLogic extends ChangeNotifier {
  PondActivityListModel state = PondActivityListModel();

  String className = "PondActivityListLogic";

  final activityToLocalConversion = const {
    "register": "Pendaftaran",
    "update": "Pembaruan",
    "connect": "Terhubung",
    "disconnect": "Terputus",
    "delete_feed_schedule": "Hapus jadwal",
    "add_feed_schedule": "Menambahkan jadwal",
  };

  final Map<String, dynamic> currPondData;

  bool isInitialized = false;
  bool isDispossed = false;

  BuildContext? _currentContext;

  final repo = PondRepository(ApiMainService());

  final PopupInfoLogic popupInfoLogic;
  final PopupConfirmLogic popupConfirmLogic;

  final VoidCallback onNavigateToPondDetail;

  PondActivityListLogic(
    this.currPondData,
    this.popupInfoLogic,
    this.popupConfirmLogic, {
    required this.onNavigateToPondDetail,
  }) {
    Logger.debug("$className - constructor", "Creating new instance");
    Logger.debug(
      "$className - constructor",
      "Delete use case initialized with currPondData: $currPondData",
    );
  }

  Future<void> init() async {
    Logger.debug(className, " - init", "START");
    if (isInitialized) {
      Logger.debug(className, " - init", "Already initialized, skipping");
      return;
    }

    isInitialized = true;

    Logger.debug(className, " - init", "Initializing notification logic");
    await _searchPondActivities();

    Logger.debug(className, " - init", "END - Initialization completed");
  }

  void toPondDetail() {
    Logger.debug(className, " - toPondDetail", "START");
    Logger.info(className, " - toPondDetail", "Navigating to pond-list screen");
    onNavigateToPondDetail();
    Logger.debug(className, " - toPondDetail", "END - Navigation completed");
  }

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

  @override
  void dispose() {
    Logger.debug(className, " - dispose", "START");

    Logger.debug(className, " - dispose", "Notification timer cancelled");
    super.dispose();
    Logger.debug(className, " - dispose", "END - Disposed successfully");
  }

  void showPopup({
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    Logger.info(
      "$className - showPopup",
      "Memanggil showPopup dari caller: $caller",
    );
    Logger.debug(
      "$className - showPopup",
      "Status: $status, Title: $title, Message: $message",
    );

    if (_currentContext != null) {
      Logger.info(
        "$className - showPopup",
        "Context tersedia, menampilkan popup",
      );
      _currentContext!.read<PopupInfoLogic>().show(
        status: status,
        title: title,
        message: message,
      );
      Logger.info("$className - showPopup", "Popup berhasil ditampilkan");
    } else {
      Logger.warning(
        "$className - showPopup",
        "Context tidak tersedia, popup tidak dapat ditampilkan",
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

  void updateSortType(String newSortType) {
    state = state.copyWith(sortType: newSortType);
    _searchPondActivities();
  }

  void updateOrderBy(String newOrderBy) {
    state = state.copyWith(orderBy: newOrderBy);
    _searchPondActivities();
  }

  void updateActivityType(String newActivityType) {
    state = state.copyWith(activityType: newActivityType);
    _searchPondActivities();
  }

  void resetScroll() {
    state = state.copyWith(
      pondActivities: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    safeNotifyListeners();
  }

  Future<void> _searchPondActivities() async {
    resetScroll();
    await loadMorePondActivities();
  }

  Future<void> loadMorePondActivities() async {
    if (state.isFetchingPondActivities ||
        (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages)) {
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    final success = await _getPondActivityList(nextPage);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage);
    }
  }

  Future<bool> _getPondActivityList(int pageNumber) async {
    Logger.debug(
      "[PondActivityListLogic] - _getPondActivityList",
      "Fetching pond activities for page $pageNumber",
    );

    final pondDetailId = currPondData['id'];
    Logger.debug(
      "$className - _getPondActivityList",
      "Pond detail: $pondDetailId",
    );

    if (pondDetailId == null || pondDetailId <= 0) {
      Logger.error("$className - _getPondActivityList", "Invalid pondDetailId");
      showPopup(
        status: "error",
        title: "Gagal Mendapatkan Daftar Aktivitas Kolam",
        message: "Kolam tidak valid, gagal mengambil daftar aktivitas kolam",
        caller: "_getPondActivityList",
      );
      return false;
    }

    state = state.copyWith(isFetchingPondActivities: true);
    safeNotifyListeners();

    try {
      final api = ApiMainService();
      final repo = PondRepository(api);

      final response = await repo.getPondActivityList(
        pondId: pondDetailId,
        orderBy: state.orderBy,
        sortType: state.sortType,
        pageNumber: pageNumber,
        pageSize: state.pageSize,
        activityType: state.activityType,
      );

      Logger.debug(
        "[PondActivityListLogic] - _getPondActivityList response",
        response,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'] ?? {};

      if (errorCode != "000") {
        final message = payload['message'] ?? 'Unknown error';
        Logger.error(
          "$className - getScheduleList",
          "API error - Code: $errorCode, Message: $message",
        );

        showPopup(
          status: "error",
          title: "Gagal Memuat Jadwal Pakan",
          message: message,
          caller: "getScheduleList",
        );
        return false;
      }

      final totalData = payload["total_data"] ?? state.totalData;

      // Convert list JSON ke List<PondActivityModel>
      final newActivities = PondActivityListModel.fromJsonList(
        payload["activity_list"] ?? [],
      );

      // Gabungkan dengan state lama
      final updatedList = [...state.pondActivities, ...newActivities];

      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        pondActivities: updatedList,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
        lastFetchedPage: pageNumber,
      );

      return true;
    } catch (e, stackTrace) {
      Logger.debug(
        "[PondActivityListLogic] - _getPondActivityList",
        "Exception: $e\nStackTrace: $stackTrace",
      );
      showPopup(
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal mendapatkan daftar aktivitas perangkat",
      );
      return false;
    } finally {
      state = state.copyWith(isFetchingPondActivities: false);
      safeNotifyListeners();
    }
  }
}
