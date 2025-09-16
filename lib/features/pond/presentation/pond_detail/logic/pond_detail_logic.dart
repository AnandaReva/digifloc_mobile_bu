import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_sensors_treshold_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_list/logic/pond_list_logic.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';

class PondDetailLogic extends ChangeNotifier {
  PondModel? pondDetailData;
  PondSensorsTresholdModel? sensorsThreshold;
  bool _isDisposed = false;

  late BuildContext _context;

  @override
  void dispose() {
    _isDisposed = true;
    Logger.debug("[PondDetailLogic] - dispose", "Logic disposed");
    super.dispose();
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

  // ======================= Context Management =======================
  void setContext(BuildContext context) {
    Logger.debug(
      "[PondDetailLogic] - setContext",
      "Setting context: ${context.widget.runtimeType}",
    );
    _context = context;
  }

  // ======================= Popup Management =======================
  void ShowPopupInfo({
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    Logger.debug(
      "[PondDetailLogic] - ShowPopupInfo - $caller",
      "Params - status: $status, title: $title, message: $message",
    );

    if (_isDisposed) {
      Logger.warning(
        "[PondDetailLogic] - ShowPopupInfo",
        "Logic disposed, cannot show popup",
      );
      return;
    }

    if (!_context.mounted) {
      Logger.warning(
        "[PondDetailLogic] - ShowPopupInfo",
        "Context not mounted, cannot show popup",
      );
      return;
    }

    try {
      _context.read<PopupInfoLogic>().show(
        status: status,
        title: title,
        message: message,
      );
      Logger.info(
        "[PondDetailLogic] - ShowPopupInfo",
        "Popup shown successfully: $title",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "[PondDetailLogic] - ShowPopupInfo",
        "Error showing popup: $e\nStack: $stackTrace",
      );
    }
  }

  Future<bool> ShowPopupConfirm({
    required String title,
    required String message,
    String confirmText = "Ya",
    String cancelText = "Tidak",
  }) async {
    final result = await showDialog<bool>(
      context: _context,
      barrierDismissible: false, // wajib pilih salah satu
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelText),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirmText),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  // ======================= Main Functions =======================
  Future<void> getPondDetail(int pondId) async {
    Logger.debug(
      "[PondDetailLogic] - getPondDetail",
      "START - pondId: $pondId, current pondDetailData: ${pondDetailData?.id ?? 'null'}",
    );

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

        ShowPopupInfo(
          status: "error",
          title: "Gagal",
          message: "Gagal mendapatkan detail kolam",
          caller: "getPondDetail",
        );
        return;
      }

      final pondDetailJson = payload['pond_detail'] ?? {};
      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "Pond detail JSON keys: ${pondDetailJson.keys.toList()}",
      );

      // Parse data
      pondDetailData = PondModel.fromJson(pondDetailJson);
      sensorsThreshold = PondSensorsTresholdModel.fromJson(pondDetailJson);

      Logger.info(
        "[PondDetailLogic] - getPondDetail",
        "SUCCESS - Pond detail loaded: ${pondDetailData?.id}, name: ${pondDetailData?.name}",
      );
      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "Sensors threshold: ${sensorsThreshold?.toJson()}",
      );

      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "[PondDetailLogic] - getPondDetail",
        "EXCEPTION - Error: $e\nStack: $stackTrace",
      );

      ShowPopupInfo(
        status: "error",
        title: "Kesalahan",
        message: "Gagal mendapatkan detail kolam",
        caller: "getPondDetail",
      );
    } finally {
      Logger.debug(
        "[PondDetailLogic] - getPondDetail",
        "END - pondId: $pondId",
      );
    }
  }

  /// 🔹 Refresh pond detail & update PondListPageLogic
  Future<void> refreshPondDetailAndUpdateList(
    int pondId,
    PondListPageLogic pondListLogic,
  ) async {
    Logger.debug(
      "[PondDetailLogic] - refreshPondDetailAndUpdateList",
      "START - pondId: $pondId, current ponds count: ${pondListLogic.state.ponds.length}",
    );

    await getPondDetail(pondId);

    if (pondDetailData != null) {
      Logger.debug(
        "[PondDetailLogic] - refreshPondDetailAndUpdateList",
        "Updating pond list with new data for pondId: $pondId",
      );

      final updatedPonds = pondListLogic.state.ponds.map((pond) {
        if (pond.id == pondId) {
          Logger.debug(
            "[PondDetailLogic] - refreshPondDetailAndUpdateList",
            "Replacing pond data: ${pond.id} -> ${pondDetailData!.id}",
          );
          return pondDetailData!;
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

  // ======================= Utility Functions =======================
  Future<void> initPondDetail(BuildContext context, int pondId) async {
    Logger.debug(
      "[PondDetailLogic] - initPondDetail",
      "START - context: ${context.widget.runtimeType}, pondId: $pondId",
    );

    setContext(context);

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

  void logCurrentState() {
    Logger.debug("[PondDetailLogic] - logCurrentState", """
      Current State:
      - pondDetailData: ${pondDetailData != null ? 'ID: ${pondDetailData!.id}, Name: ${pondDetailData!.name}' : 'null'}
      - sensorsThreshold: ${sensorsThreshold != null ? 'Exists' : 'null'}
      - isDisposed: $_isDisposed
      - context mounted: ${_context.mounted}
      """);
  }

  // ==================== SCHEDULE FORM ======================
  bool isAddingSchedule = false;
  bool isFetchingFeedDetail = false;

  /// Toggle tampilan form jadwal (tambah <-> list)
  void toggleScheduleForm() {
    isAddingSchedule = !isAddingSchedule;
    notifyListeners();
  }

  // Optional: jika ingin reset form saat toggle kembali ke list
  void resetScheduleForm() {
    isAddingSchedule = false;
    notifyListeners();
  }

  void toPondListPage() {
    Logger.debug("[PondDetailLogic] - [PondDetailLogic] - toPondListPage ");
    final appRouter = AppRouter(isAuthenticated: true);
    appRouter.router.go("/pond-list-page");
  }
}
// class PondDetailLogic extends ChangeNotifier {
//   PondDetailModel? pondDetailData;
//   PondSensorsTresholdModel? sensorsThreshold;

//   bool isAddingSchedule = false;
//   bool isFetchingFeedDetail = false;

//   late BuildContext _context;

//   // ======================= Helpers =======================

//   void setContext(BuildContext context) {
//     _context = context;
//   }

//   void ShowPopupInfo({
//     required String status,
//     required String title,
//     required String message,
//   }) {
//     _context.read<PopupInfoLogic>().show(
//       status: status,
//       title: title,
//       message: message,
//     );
//   }

//   Future<bool> ShowPopupInfoConfirm({
//     required String title,
//     required String message,
//     String confirmText = "Ya",
//     String cancelText = "Tidak",
//   }) async {
//     final result = await showDialog<bool>(
//       context: _context,
//       barrierDismissible: false, // wajib pilih salah satu
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text(title),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(false),
//               child: Text(cancelText),
//             ),
//             ElevatedButton(
//               onPressed: () => Navigator.of(context).pop(true),
//               child: Text(confirmText),
//             ),
//           ],
//         );
//       },
//     );

//     return result ?? false; // jika ditutup tanpa pilih, default false
//   }

//   // ========================

//   void setRefreshCallback(VoidCallback callback) {}

//   void giveFeedNow() {
//     Logger.debug("[PondDetailLogic] - PondDetailLogic: giveFeedNow() called.");
//     // TODO: Implement feed dispensing logic
//   }

//   void toPondListPage() {
//     Logger.debug("[PondDetailLogic] - [PondDetailLogic] - toPondListPage ");
//     final appRouter = AppRouter(isAuthenticated: true);
//     appRouter.router.go("/pond-list-page");
//   }

//   // ===================== API =======================
//   Future<void> init(BuildContext context, int pondId) async {
//     if (pondId <= 0) return;

//     setContext(context);
//     await getPondDetail(pondId);
//   }

//   Future<void> getPondDetail(int pondId) async {
//     try {
//       final api = ApiMainService();
//       final repo = PondRepository(api);

//       final response = await repo.getPondDetail(pondId);
//       Logger.debug("[PondDetailLogic] - getPondDetail", "response: $response");

//       final payload = response['payload'];
//       final errorCode = response['error_code'] ?? "500";

//       if (payload["status"] != "success" || payload == null) {
//         Logger.error(
//           "[PondDetailLogic] - getPondDetail",
//           "ErrorCode: $errorCode",
//         );
//         ShowPopupInfo(
//           status: "error",
//           title: "Gagal",
//           message: "Gagal mendapatkan detail kolam",
//         );
//         return;
//       }

//       // Parse pond detail dan sensors threshold secara terpisah
//       final pondDetailJson = payload['pond_detail'] ?? {};

//       pondDetailData = PondDetailModel.fromJson(pondDetailJson);
//       sensorsThreshold = PondSensorsTresholdModel.fromJson(pondDetailJson);
//     } catch (e, stackTrace) {
//       Logger.error(
//         "[PondDetailLogic] getPondDetail",
//         "Exception: $e\nStackTrace: $stackTrace",
//       );
//       ShowPopupInfo(
//         status: "error",
//         title: "Kesalahan",
//         message: "Gagal mendapatkan detail kolam",
//       );
//     }
//   }

//   // ==================== SCHEDULE FORM ======================
//   /// Toggle tampilan form jadwal (tambah <-> list)
//   void toggleScheduleForm() {
//     isAddingSchedule = !isAddingSchedule;
//     notifyListeners();
//   }

//   // Optional: jika ingin reset form saat toggle kembali ke list
//   void resetScheduleForm() {
//     isAddingSchedule = false;
//     notifyListeners();
//   }
// }


/* final pondDetailLogic = Provider.of<PondDetailLogic>(context, listen: false);

bool confirmed = await pondDetailLogic.ShowPopupInfoConfirm(
  title: "Konfirmasi Hapus",
  message: "Apakah kamu yakin ingin menghapus jadwal ini?",
);

if (confirmed) {
  // Lanjut ke hapus data
} else {
  // Batalkan
} */