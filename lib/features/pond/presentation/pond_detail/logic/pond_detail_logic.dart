import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_list/logic/pond_list_logic.dart';
import 'package:flutter/material.dart';

class PondDetailLogic with ChangeNotifier {
  // ================= State =================
  PondModel? _pondDetailData;
  bool _isDisposed = false;
  bool _isLoading = false;
  bool _isAddingSchedule = false;
  bool _isFetchingFeedDetail = false;

  // ================= Callbacks =================
  final Function() onNavigateToPondList;
  final Function(String status, String title, String message) onShowPopupInfo;
  final Future<bool> Function(String title, String message, {String confirmText, String cancelText}) onShowConfirmPopup;

  PondDetailLogic({
    required this.onNavigateToPondList,
    required this.onShowPopupInfo,
    required this.onShowConfirmPopup,
  });

  // ================= Getters =================
  bool get isDisposed => _isDisposed;
  bool get isLoading => _isLoading;
  bool get isAddingSchedule => _isAddingSchedule;
  bool get isFetchingFeedDetail => _isFetchingFeedDetail;
  PondModel? get pondDetailData => _pondDetailData;

  // ================ Helper =================
  void _setLoading(bool loading) {
    _isLoading = loading;
    Logger.debug("[PondDetailLogic] - _setLoading", "STATE CHANGE - isLoading=$_isLoading");
    notifyListeners();
  }

  void _setAddingSchedule(bool adding) {
    _isAddingSchedule = adding;
    Logger.debug("[PondDetailLogic] - _setAddingSchedule", "STATE CHANGE - isAddingSchedule=$_isAddingSchedule");
    notifyListeners();
  }

  void _setFetchingFeedDetail(bool fetching) {
    _isFetchingFeedDetail = fetching;
    Logger.debug("[PondDetailLogic] - _setFetchingFeedDetail", "STATE CHANGE - isFetchingFeedDetail=$_isFetchingFeedDetail");
    notifyListeners();
  }

  void safeNotifyListeners() {
    if (_isDisposed) {
      Logger.warning(
        "[PondDetailLogic] - safeNotifyListeners",
        "Logic already disposed, skipping notify",
      );
      return;
    }
    try {
      notifyListeners();
      Logger.debug(
        "[PondDetailLogic] - safeNotifyListeners",
        "Listeners notified successfully",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "[PondDetailLogic] - safeNotifyListeners",
        "Error notifying listeners: $e\nStack: $stackTrace",
      );
    }
  }

  // ================= Business Logic =================
  Future<void> initPondDetail(int pondId) async {
    Logger.debug(
      "[PondDetailLogic] - initPondDetail",
      "START - pondId: $pondId",
    );

    if (pondId <= 0) {
      Logger.error(
        "[PondDetailLogic] - initPondDetail",
        "Invalid pondId: $pondId",
      );
      return;
    }

    await getPondDetail(pondId);
    Logger.debug("[PondDetailLogic] - initPondDetail", "END");
  }

  Future<void> getPondDetail(int pondId) async {
    Logger.debug(
      "[PondDetailLogic] - getPondDetail",
      "START - pondId: $pondId, current pondDetailData: ${_pondDetailData?.id ?? 'null'}",
    );

    _setLoading(true);

    try {
      final api = ApiMainService();
      final repo = PondRepository(api);

      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "Calling repo.getPondDetail($pondId)",
      );

      final response = await repo.getPondDetail(pondId);
      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "API Response received: ${response.containsKey('payload')}",
      );

      final payload = response['payload'];
      final errorCode = response['error_code'] ?? "unknown";

      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "Payload status: ${payload?["status"]}, error_code: $errorCode",
      );

      if (payload == null || payload["status"] != "success") {
        Logger.error(
          "[PondDetailLogic] - getPondDetail",
          "Invalid response - status: ${payload?["status"]}, error_code: $errorCode",
        );

        onShowPopupInfo(
          "error",
          "Gagal",
          "Gagal mendapatkan detail kolam",
        );
        return;
      }

      final pondDetailJson = payload['pond_detail'] ?? {};
      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "Pond detail JSON keys: ${pondDetailJson.keys.toList()}",
      );

      // Parse data
      _pondDetailData = PondModel.fromJson(pondDetailJson);

      Logger.info(
        "[PondDetailLogic] - getPondDetail",
        "SUCCESS - Pond detail loaded: ${_pondDetailData?.id}, name: ${_pondDetailData?.name}",
      );

      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "[PondDetailLogic] - getPondDetail",
        "EXCEPTION - Error: $e\nStack: $stackTrace",
      );

      onShowPopupInfo(
        "error",
        "Kesalahan",
        "Gagal mendapatkan detail kolam",
      );
    } finally {
      _setLoading(false);
      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "END - pondId: $pondId",
      );
    }
  }

  /// 🔹 Refresh pond detail & update PondListPageLogic
  Future<void> refreshPondDetailAndUpdateList(
    int pondId,
    PondListLogic pondListLogic,
  ) async {
    Logger.debug(
      "[PondDetailLogic] - refreshPondDetailAndUpdateList",
      "START - pondId: $pondId, current ponds count: ${pondListLogic.state.ponds.length}",
    );

    await getPondDetail(pondId);

    if (_pondDetailData != null) {
      Logger.debug(
        "[PondDetailLogic] - refreshPondDetailAndUpdateList",
        "Updating pond list with new data for pondId: $pondId",
      );

      final updatedPonds = pondListLogic.state.ponds.map((pond) {
        if (pond.id == pondId) {
          Logger.debug(
            "[PondDetailLogic] - refreshPondDetailAndUpdateList",
            "Replacing pond data: ${pond.id} -> ${_pondDetailData!.id}",
          );
          return _pondDetailData!;
        }
        return pond;
      }).toList();

      Logger.debug(
        "[PondDetailLogic] - refreshPondDetailAndUpdateList",
        "Updated ponds list length: ${updatedPonds.length}",
      );

      pondListLogic.state = pondListLogic.state.copyWith(ponds: updatedPonds);
      pondListLogic.safeNotifyListeners();

      Logger.info(
        "[PondDetailLogic] - refreshPondDetailAndUpdateList",
        "SUCCESS - Pond list updated with fresh data for pondId: $pondId",
      );
    } else {
      Logger.warning(
        "[PondDetailLogic] - refreshPondDetailAndUpdateList",
        "pondDetailData is null, cannot update list",
      );
    }

    Logger.debug("[PondDetailLogic] - refreshPondDetailAndUpdateList", "END");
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
    Logger.debug("[PondDetailLogic] - toPondList", "START");
    onNavigateToPondList();
    Logger.info(
      "[PondDetailLogic] - toPondList",
      "Navigating to pond-list screen",
    );
    Logger.debug("[PondDetailLogic] - toPondList", "END");
  }

  // ================= Utility Functions =================
  void logCurrentState() {
    Logger.debug("[PondDetailLogic] - logCurrentState", """
      Current State:
      - pondDetailData: ${_pondDetailData != null ? 'ID: ${_pondDetailData!.id}, Name: ${_pondDetailData!.name}' : 'null'}
      - isDisposed: $_isDisposed
      - isLoading: $_isLoading
      - isAddingSchedule: $_isAddingSchedule
      - isFetchingFeedDetail: $_isFetchingFeedDetail
      """);
  }

  @override
  void dispose() {
    _isDisposed = true;
    Logger.debug("[PondDetailLogic] - dispose", "Logic disposed");
    super.dispose();
  }
}