import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_list/logic/pond_list_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondDetailLogic with ChangeNotifier {
  final className = "[PondDetailLogixc]";
  // ================= State =================
  PondModel? _pondDetailData;
  bool _isDisposed = false;
  bool _isAddingSchedule = false;

  final PopupInfoLogic popupInfoLogic;

  BuildContext? _currentContext;
  bool _isInitialized = false;

  // ================= Callbacks =================
  final Function() onNavigateToPondList;

  PondDetailLogic(this.popupInfoLogic, {required this.onNavigateToPondList});
  // ================= Getters =================
  bool get isDisposed => _isDisposed;
  bool get isAddingSchedule => _isAddingSchedule;

  PondModel? get pondDetailData => _pondDetailData;

  // ================ Helper =================

  void safeNotifyListeners() {
    if (_isDisposed) {
      Logger.warning(
        "$className - safeNotifyListeners",
        "Logic already disposed, skipping notify",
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
        "Error notifying listeners: $e\nStack: $stackTrace",
      );
    }
  }

  // === POPUP INFO ===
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

  // === POPUP CONFIRM ===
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

  void _setAddingSchedule(bool adding) {
    _isAddingSchedule = adding;
    Logger.debug(
      "$className - _setAddingSchedule",
      "STATE CHANGE - isAddingSchedule=$_isAddingSchedule",
    );
    notifyListeners();
  }

  // ================= Business Logic =================
  Future<void> init(int pondId) async {
    if (_isInitialized) {
      Logger.info("$className - init", "Sudah diinisialisasi, skip");
      return;
    }

    _isInitialized = true;
    Logger.debug("$className - initPondDetail", "START - pondId: $pondId");

    if (pondId <= 0) {
      Logger.error("$className - initPondDetail", "Invalid pondId: $pondId");
      return;
    }

    await getPondDetail(pondId);
    Logger.debug("$className - initPondDetail", "END");
  }

  Future<void> getPondDetail(int pondId, {bool isBackground = false}) async {
    Logger.debug(
      "$className - getPondDetail",
      "START - pondId: $pondId, current pondDetailData: ${_pondDetailData?.id ?? 'null'}",
    );

    if (!isBackground) showLoading();

    try {
      final api = ApiMainService();
      final repo = PondRepository(api);

      Logger.debug(
        "$className - getPondDetail",
        "Calling repo.getPondDetail($pondId)",
      );

      final response = await repo.getPondDetail(pondId);
      Logger.debug(
        "$className - getPondDetail",
        "API Response received: ${response.containsKey('payload')}",
      );

      final payload = response['payload'];
      final errorCode = response['error_code'] ?? "unknown";

      Logger.debug(
        "$className - getPondDetail",
        "Payload status: ${payload?["status"]}, error_code: $errorCode",
      );

      if (payload == null || payload["status"] != "success") {
        Logger.error(
          "$className - getPondDetail",
          "Invalid response - status: ${payload?["status"]}, error_code: $errorCode",
        );

        showPopup(
          status: "error",
          title: "Gagal",
          message: "Gagal mendapatkan detail kolam",
          caller: "getPondDetail",
        );
        return;
      }

      final pondDetailJson = payload['pond_detail'] ?? {};
      Logger.debug(
        "$className - getPondDetail",
        "Pond detail JSON keys: ${pondDetailJson.keys.toList()}",
      );

      // Parse data
      _pondDetailData = PondModel.fromJson(pondDetailJson);

      // Logger.info(
      //   "$className - getPondDetail",
      //   "SUCCESS - Pond detail loaded: ${_pondDetailData?.id}, name: ${_pondDetailData?.name}",
      // );
      Logger.info(
        className,
        " CCTV 7: Data diterima dari Server. Berat Pakan: ${_pondDetailData?.currentFeedWeight} kg",
      );

      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "$className - getPondDetail",
        "EXCEPTION - Error: $e\nStack: $stackTrace",
      );

      showPopup(
        status: "error",
        title: "Gagal Memuat Data",
        message: "Gagal mendapatkan detail kolam",
        caller: "getPondList",
      );
    } finally {
      Logger.debug("$className - getPondDetail", "END - pondId: $pondId");
      if (!isBackground) {
         hideLoading();
      }
    }
  }

  /// 🔹 Refresh pond detail & update PondListPageLogic
  Future<void> refreshPondDetailAndUpdateList(
    int pondId,
    PondListLogic pondListLogic,
  ) async {
    Logger.debug(
      "$className - refreshPondDetailAndUpdateList",
      "START - pondId: $pondId, current ponds count: ${pondListLogic.state.ponds.length}",
    );

    await getPondDetail(pondId);

    if (_pondDetailData != null) {
      Logger.debug(
        "$className - refreshPondDetailAndUpdateList",
        "Updating pond list with new data for pondId: $pondId",
      );

      final updatedPonds = pondListLogic.state.ponds.map((pond) {
        if (pond.id == pondId) {
          Logger.debug(
            "$className - refreshPondDetailAndUpdateList",
            "Replacing pond data: ${pond.id} -> ${_pondDetailData!.id}",
          );
          return _pondDetailData!;
        }
        return pond;
      }).toList();

      Logger.debug(
        "$className - refreshPondDetailAndUpdateList",
        "Updated ponds list length: ${updatedPonds.length}",
      );

      pondListLogic.state = pondListLogic.state.copyWith(ponds: updatedPonds);
      pondListLogic.safeNotifyListeners();

      Logger.info(
        "$className - refreshPondDetailAndUpdateList",
        "SUCCESS - Pond list updated with fresh data for pondId: $pondId",
      );
    } else {
      Logger.warning(
        "$className - refreshPondDetailAndUpdateList",
        "pondDetailData is null, cannot update list",
      );
    }

    Logger.debug("$className - refreshPondDetailAndUpdateList", "END");
  }

  // ==================== SCHEDULE FORM ======================
  /// Toggle tampilan form jadwal (tambah <-> list)
  void toggleScheduleForm() {
    _setAddingSchedule(!_isAddingSchedule);
  }

  /// Reset form schedule
  void resetScheduleForm() {
    _setAddingSchedule(false);
  }

  // ================= Navigation =================
  void toPondList() {
    Logger.debug("$className - toPondList", "START");
    onNavigateToPondList();
    Logger.info("$className - toPondList", "Navigating to pond-list screen");
    Logger.debug("$className - toPondList", "END");
  }

  // ================= Utility Functions =================
  void logCurrentState() {
    Logger.debug("$className - logCurrentState", """
      Current State:
      - pondDetailData: ${_pondDetailData != null ? 'ID: ${_pondDetailData!.id}, Name: ${_pondDetailData!.name}' : 'null'}
      - isDisposed: $_isDisposed
      - isAddingSchedule: $_isAddingSchedule
   
      """);
  }

  @override
  void dispose() {
    _isDisposed = true;
    Logger.debug("$className - dispose", "Logic disposed");
    super.dispose();
  }
}
