import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_schedule/logic/pond_feed_schedule_delete_data_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_list_model.dart';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleListLogic extends ChangeNotifier {
  final className = "[PondFeedScheduleListLogic]";

  final repo = FeedScheduleRepository(ApiMainService());
  final deleteLogic = PondFeedScheduleDeleteDataLogic();

  
  final Map<String, dynamic> currPondData;
  PondFeedScheduleListModel state = PondFeedScheduleListModel();

  bool _isDisposed = false;
  bool _isInitialized = false;
  BuildContext? _currentContext;

  final PopupInfoLogic popupInfoLogic;
  final PopupConfirmLogic popupConfirmLogic;

  PondFeedScheduleListLogic(
    this.currPondData,
    this.popupInfoLogic,
    this.popupConfirmLogic,
  ) {
    Logger.debug("$className - constructor", "Creating new instance");

    Logger.debug(
      "$className - constructor",
      "Delete use case initialized with currPondData: $currPondData",
    );
  }


  // ================= Lifecycle =================
  Future<void> init(BuildContext context) async {
    Logger.debug("$className - init", "START - context: $context");

    if (_isInitialized) {
      Logger.info("$className - init", "Already initialized, skipping init()");
      return;
    }

    _isInitialized = true;

    getScheduleList;
    Logger.debug(
      "$className - init",
      "STATE CHANGE - isInitialized=$_isInitialized",
    );

    _currentContext = context;
    Logger.debug("$className - init", "Context stored: $_currentContext");

    Logger.debug("$className - init", "Calling getScheduleList()");
    await getScheduleList();

    Logger.debug("$className - init", "END");
  }

  @override
  void dispose() {
    Logger.debug("$className - dispose", "START");

    _isDisposed = true;
    Logger.debug(
      "$className - dispose",
      "STATE CHANGE - isDisposed=$_isDisposed",
    );

    Logger.debug("$className - dispose", "END");
    super.dispose();
  }

  // ================= Helper =================
  void safeNotifyListeners() {
    if (_isDisposed) {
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
    required String confirmText,
    VoidCallback? onCancel,
  }) {
    Logger.info("$className - showConfirm", "Memanggil showConfirm");
    Logger.debug(
      "$className - showConfirm",
      "Title: $title, Message: $message, ConfirmText: $confirmText",
    );

    if (_currentContext != null) {
      Logger.info(
        "$className - showConfirm",
        "Context tersedia, menampilkan popup konfirmasi",
      );
      _currentContext!.read<PopupConfirmLogic>().show(
        title: title,
        message: message,
        onConfirm: onConfirm,
        confirmText: confirmText,
        onCancel: onCancel,
      );
      Logger.info(
        "$className - showConfirm",
        "Popup konfirmasi berhasil ditampilkan",
      );
    } else {
      Logger.warning(
        "$className - showConfirm",
        "Context tidak tersedia, popup konfirmasi tidak dapat ditampilkan",
      );
    }
  }

  // === LOADING SPINNER ===
  void showLoading() {
    Logger.info("$className - showLoading", "Menampilkan loading spinner");
    LoadingSpinnerLogic.show();
    Logger.info("$className - showLoading", "Loading spinner ditampilkan");
  }

  void hideLoading() {
    Logger.info("$className - hideLoading", "Menyembunyikan loading spinner");
    LoadingSpinnerLogic.hide();
    Logger.info("$className - hideLoading", "Loading spinner disembunyikan");
  }

  Future<bool> getScheduleList() async {
    Logger.debug("$className - getScheduleList", "START");

    final pondDetailId = currPondData['id'];
    Logger.debug("$className - getScheduleList", "Pond detail: $pondDetailId");

    if (pondDetailId == null || pondDetailId <= 0) {
      Logger.error("$className - getScheduleList", "Invalid pondDetailId");
      showPopup(
        status: "error",
        title: "Gagal Mendapatkan Jadwal",
        message: "Kolam tidak valid, gagal mengambil jadwal pakan",
        caller: "getScheduleList",
      );
      return false;
    }

    Logger.debug("$className - getScheduleList", "Fetching schedules...");
    state = state.copyWith(isFetchingSchedules: true);
    safeNotifyListeners();

    try {
      final response = await repo.getScheduleList(pondDetailId);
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

      final List schedulesJson = payload["schedule_list"] ?? [];
      Logger.debug(
        "$className - getScheduleList",
        "Schedules fetched: ${schedulesJson.length}",
      );

      final schedules = schedulesJson
          .map((s) => PondFeedScheduleModel.fromJson(s))
          .toList();

      final totalData = payload["total_data"] ?? schedules.length;

      state = state.copyWith(
        schedules: schedules,
        totalData: totalData,
        isFetchingSchedules: false,
      );

      Logger.info(
        "$className - getScheduleList",
        "Successfully fetched ${schedules.length} schedules",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error(
        "$className - getScheduleList",
        "Exception: $e\nStack: $stackTrace",
      );
      showPopup(
        status: "error",
        title: "Gagal Memuat Jadwal Pakan",
        message: "Terjadi kesalahan saat mengambil jadwal pakan",
        caller: "getScheduleList",
      );
      return false;
    } finally {
      state = state.copyWith(isFetchingSchedules: false);
      safeNotifyListeners();
      Logger.debug("$className - getScheduleList", "END");
    }
  }

  /* Future<bool> getScheduleList(int pageNumber) async {
    Logger.debug(
      "$className - getScheduleList",
      "START - pageNumber: $pageNumber",
    );

    final pondDetailId = currPondData['id'] ?? null;
    Logger.debug("$className - getScheduleList", "Pond detail: $pondDetailId");

    if (pondDetailId == null || pondDetailId <= 0) {
      Logger.error(
        "$className - getScheduleList",
        "Invalid pondDetailId: $pondDetailId",
      );

      showPopup(
        status: "error",
        title: "Gagal Mendapatkan Daftar Kolam",
        message: "Terjadi kesalahan saat mendapatkan daftar kolam",
        caller: "getScheduleList",
      );
      return false;
    }

    Logger.debug(
      "$className - getScheduleList",
      "Setting isFetchingSchedules to true",
    );
    state = state.copyWith(isFetchingSchedules: true);
    safeNotifyListeners();

    try {
      Logger.debug(
        "$className - getScheduleList",
        "API and repository initialized",
      );

      Logger.debug(
        "$className - getScheduleList",
        "Calling repo.getScheduleList(${pondDetailId})",
      );
      final response = await repo.getScheduleList(pondDetailId);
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

      final List newSchedules = payload?["schedule_list"] ?? [];
      Logger.debug(
        "$className - getScheduleList",
        "New schedules count: ${newSchedules.length}",
      );

      final updatedSchedules = List<PondFeedScheduleModel>.from(
        state.schedules,
      );
      Logger.debug(
        "$className - getScheduleList",
        "Current schedules count: ${updatedSchedules.length}",
      );

      for (var s in newSchedules) {
        final schedule = PondFeedScheduleModel.fromJson(s);
        Logger.debug(
          "$className - getScheduleList",
          "Processing schedule ID: ${schedule.id}",
        );

        if (!updatedSchedules.any((d) => d.id == schedule.id)) {
          Logger.debug(
            "$className - getScheduleList",
            "Adding new schedule ID: ${schedule.id}",
          );
          updatedSchedules.add(schedule);
        } else {
          Logger.debug(
            "$className - getScheduleList",
            "Skipping duplicate schedule ID: ${schedule.id}",
          );
        }
      }

      final totalData = payload?["total_data"] ?? 0;
      final totalPages = (totalData / state.pageSize).ceil();
      Logger.debug(
        "$className - getScheduleList",
        "Total data: $totalData, Page size: ${state.pageSize}, Total pages: $totalPages",
      );

      state = state.copyWith(
        schedules: updatedSchedules,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
      );

      Logger.debug(
        "$className - getScheduleList",
        "STATE CHANGE - schedules: ${state.schedules.length}, totalData: $totalData, totalPages: $totalPages, currentPage: $pageNumber",
      );

      Logger.info(
        "$className - getScheduleList",
        "Successfully fetched ${newSchedules.length} schedules",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error(
        "$className - getScheduleList",
        "Exception in getScheduleList: $e\nStack: $stackTrace",
      );

      showPopup(
        status: "error",

        title: "Gagal MemuatDaftar  Jadwal Pakan",
        message: "Gagal mendapatkan daftar jadwal pakan",
        caller: "getScheduleList",
      );
      return false;
    } finally {
      Logger.debug(
        "$className - getScheduleList",
        "Setting isFetchingSchedules to false",
      );
      state = state.copyWith(isFetchingSchedules: false);
      safeNotifyListeners();
      Logger.debug("$className - getScheduleList", "END");
    }
  } */

  // ================= Delete schedule =================
  Future<void> deleteSchedule(BuildContext context, int scheduleId) async {
    Logger.debug(
      "$className - deleteSchedule",
      "START - scheduleId: $scheduleId",
    );

    Logger.debug("$className - deleteSchedule", "Showing confirmation dialog");
    showConfirm(
      title: "Konfirmasi Hapus",
      message: "Apakah kamu yakin ingin menghapus jadwal ini?",
      confirmText: "Ya",
      onConfirm: () {
        Logger.debug(
          "$className - deleteSchedule",
          "User confirmed deletion, calling onDeleteConfirm",
        );
        onDeleteConfirm(context, scheduleId);
      },
      onCancel: () {
        Logger.debug("$className - deleteSchedule", "User cancelled deletion");
      },
    );

    Logger.debug("$className - deleteSchedule", "END");
  }

  Future<void> onDeleteConfirm(BuildContext context, int scheduleId) async {
    Logger.debug(
      "$className - onDeleteConfirm",
      "START - scheduleId: $scheduleId",
    );

    Logger.debug("$className - onDeleteConfirm", "PondDetailLogic obtained");
    final pondDetailId = currPondData['id'] ?? null;
    Logger.debug("$className - onDeleteConfirm", "Pond detail: $pondDetailId");
    if (pondDetailId == null || pondDetailId <= 0) {
      Logger.error(
        "$className - onDeleteConfirm",
        "Invalid pondDetailId: $pondDetailId",
      );
      showPopup(
        status: "error",
        title: "Gagal Menghapus Jadwal Pakan",
        message: "Terjadi kesalahan saat menghapus jadwal pakan",
        caller: "onDeleteConfirm",
      );
      return;
    }
    final result = await deleteLogic.deletePondscheduleDta(
      scheduleId: scheduleId,
      pondId: pondDetailId,
      schedules: state.schedules,
      onUpdateList: (updatedList) {
        Logger.debug(
          "$className - onDeleteConfirm",
          "Updating schedule list in state, new count: ${updatedList.length}",
        );
        state = state.copyWith(schedules: updatedList);
        safeNotifyListeners();
      },
      onError: (code, message) {
        Logger.error(
          "$className - onDeleteConfirm",
          "Delete error - Code: $code, Message: $message",
        );
        showPopup(
          status: "error",
          title: "Gagal Menghapus Jadwal Pakan",
          message: message,
          caller: "onDeleteConfirm",
        );
      },
      onUpdateTotalData: (newTotal) {

        showPopup(status: "success", title: "Berhasil Menghapus Jadwal", message: "");
        Logger.debug(
          "$className - onDeleteConfirm",
          "Updating totalData from ${state.totalData} to $newTotal",
        );
        state = state.copyWith(totalData: newTotal);
        safeNotifyListeners();
      },
      totalData: state.totalData,
    );

    return result
        ? Logger.debug(
            "$className - onDeleteConfirm",
            "Schedule deletion successful",
          )
        : Logger.debug(
            "$className - onDeleteConfirm",
            "Schedule deletion failed or cancelled",
          );
  }

  // ================= UI helper =================
  bool isExpanded(int scheduleId) {
    final isExpanded = state.expandedSchedules.contains(scheduleId);
    Logger.debug(
      "$className - isExpanded",
      "scheduleId: $scheduleId, isExpanded: $isExpanded",
    );
    return isExpanded;
  }

  void toggleExpanded(int scheduleId) {
    Logger.debug(
      "$className - toggleExpanded",
      "START - scheduleId: $scheduleId",
    );
    Logger.debug(
      "$className - toggleExpanded",
      "Current expanded schedules: ${state.expandedSchedules}",
    );

    final updatedExpanded = Set<int>.from(state.expandedSchedules);
    if (updatedExpanded.contains(scheduleId)) {
      Logger.debug(
        "$className - toggleExpanded",
        "Removing scheduleId: $scheduleId from expanded",
      );
      updatedExpanded.remove(scheduleId);
    } else {
      Logger.debug("Adding scheduleId: $scheduleId to expanded");
      updatedExpanded.add(scheduleId);
    }

    state = state.copyWith(expandedSchedules: updatedExpanded);
    Logger.debug(
      "$className - toggleExpanded",
      "STATE CHANGE - expandedSchedules: ${state.expandedSchedules}",
    );

    safeNotifyListeners();
    Logger.debug("$className - toggleExpanded", "END");
  }
}
