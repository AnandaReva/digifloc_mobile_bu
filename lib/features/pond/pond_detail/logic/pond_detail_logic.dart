import 'package:digifloc_mobile_service/features/pond/pond_detail/model/pond_detail_data_model.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/model/pond_sensors_treshold_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/globalVar.dart';

class PondDetailLogic extends ChangeNotifier {
  final PondRepository repo = PondRepository(ApiMainService());

  /// State pond detail dan sensor threshold dipisah
  PondDetailDataModel? pondDetailData;
  PondSensorsTresholdModel? sensorsThreshold;

  bool isAddingSchedule = false;
  bool isFetchingFeedDetail = false;

  VoidCallback? _onRefreshUI;

  // ======================= Helpers =======================
  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "safeNotifyListeners",
        "Error calling notifyListeners: $e\n$stackTrace",
      );
    }
  }

  void setRefreshCallback(VoidCallback callback) {
    _onRefreshUI = callback;
  }

  void toggleScheduleForm() {
    isAddingSchedule = !isAddingSchedule;
    safeNotifyListeners();
  }

  void giveFeedNow() {
    Logger.debug("PondDetailLogic: giveFeedNow() called.");
    // TODO: Implement feed dispensing logic
  }

  void toPondListPage() {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  // ===================== API =======================
  Future<void> init(int pondId) async {
    if (pondId <= 0) return;

    safeNotifyListeners();
    await _getPondDetail(pondId);
    safeNotifyListeners();
  }

  Future<void> _getPondDetail(int pondId) async {
    try {
      final response = await repo.getPondDetail(pondId);
      Logger.debug("_getPondDetail", "response: $response");

      final payload = response['payload'];
      final errorCode = response['error_code'] ?? "500";

      if (response["status"] != "success" || payload == null) {
        Logger.debug("_getPondDetail", "ErrorCode: $errorCode");
        _handleProcessResponse(errorCode, "Gagal mendapatkan detail kolam");
        return;
      }

      // Parse pond detail dan sensors threshold secara terpisah
      final pondDetailJson = payload['pond_detail'] ?? {};

      pondDetailData = PondDetailDataModel.fromJson(pondDetailJson);
      sensorsThreshold = PondSensorsTresholdModel.fromJson(pondDetailJson);

      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.debug("_getPondDetail", "Exception: $e\nStackTrace: $stackTrace");
      _handleProcessResponse("500", "Gagal mendapatkan detail kolam");
    }
  }

  // =================== POPUP INFO BOX ======================
  void _handleProcessResponse(String code, String message) {
    String title;
    String status;

    switch (code) {
      case "000":
        title = "Sukses";
        status = "success";
        break;
      case "401":
        title = "Unauthorized";
        status = "error";
        break;
      case "403":
        title = "Akses Ditolak";
        status = "error";
        break;
      case "400":
        title = "Bad Request";
        status = "warning";
        break;
      case "500":
        title = "Kesalahan Server";
        status = "error";
        break;
      default:
        title = "Informasi";
        status = "info";
    }

    GlobalVar.status = status;
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message;
    GlobalVar.popUpInfoBoxVisible = true;

    if (_onRefreshUI != null) {
      _onRefreshUI!();
    } else {
      safeNotifyListeners();
    }
  }

  // =================== POPUP CONFIRMATION ==================
  void handleConfirmation({
    required String title,
    required String message,
    required String status,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    GlobalVar.confirmationTitle = title;
    GlobalVar.confirmationMessage = message;
    GlobalVar.confirmationStatus = status;
    GlobalVar.onConfirmCallback = onConfirm;
    GlobalVar.onCancelCallback = onCancel;
    GlobalVar.popUpConfirmationBoxVisible = true;

    safeNotifyListeners();
  }
}
