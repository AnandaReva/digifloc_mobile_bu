import 'package:digifloc_mobile_service/components/feed/cycle.dart';
import 'package:digifloc_mobile_service/components/feed/feed.dart';
import 'package:digifloc_mobile_service/components/pond/pondActivityListPage.dart';
import 'package:digifloc_mobile_service/components/parts/popUpConfirmationBox.dart';
import 'package:digifloc_mobile_service/components/parts/popUpInfoBox.dart';
import 'package:digifloc_mobile_service/components/schedule/addScheduleData.dart';
import 'package:digifloc_mobile_service/components/schedule/scheduleList.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import "package:digifloc_mobile_service/components/pond/realTimeMonitoring.dart";
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondDetailpageUi extends StatelessWidget {
  final int pondId;
  const PondDetailpageUi({super.key, required this.pondId});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PondDetailpageUiLogic()..init(pondId),
        ),
        ChangeNotifierProvider(create: (context) => FeedLogic()..init(context)),
      ],
      child: Builder(
        builder: (context) {
          final logic = Provider.of<PondDetailpageUiLogic>(context);
          final pondName = logic.pondDetailData?['name'] ?? "-";

          return Scaffold(
            appBar: AppBar(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              title: Text(
                pondName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => logic._toPondListPage(),
              ),
              actions: [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'activity_list') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PondActivityListPage(),
                        ),
                      );
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'activity_list',
                          child: Text('Aktivitas Kolam'),
                        ),
                      ],
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
            body: Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: PondDetailpageUiUI(),
                ),

                // PopUpInfoBox
                if (GlobalVar.popUpInfoBoxVisible)
                  PopUpInfoBoxUI(
                    onClose: () {
                      GlobalVar.popUpInfoBoxVisible = false;
                      Provider.of<PondDetailpageUiLogic>(
                        context,
                        listen: false,
                      ).safeNotifyListeners();
                    },
                  ),

                // PopUpConfirmation
                if (GlobalVar.popUpConfirmationBoxVisible)
                  PopUpConfirmationUI(
                    onClose: () {
                      GlobalVar.popUpConfirmationBoxVisible = false;
                      Provider.of<PondDetailpageUiLogic>(
                        context,
                        listen: false,
                      ).safeNotifyListeners();
                    },
                    onConfirm: () {
                      if (GlobalVar.onConfirmCallback != null) {
                        GlobalVar.onConfirmCallback!();
                      }
                      GlobalVar.popUpConfirmationBoxVisible = false;
                      Provider.of<PondDetailpageUiLogic>(
                        context,
                        listen: false,
                      ).safeNotifyListeners();
                    },
                    onCancel: () {
                      if (GlobalVar.onCancelCallback != null) {
                        GlobalVar.onCancelCallback!();
                      }
                      GlobalVar.popUpConfirmationBoxVisible = false;
                      Provider.of<PondDetailpageUiLogic>(
                        context,
                        listen: false,
                      ).safeNotifyListeners();
                    },
                  ),
              ],
            ),
            backgroundColor: Colors.grey[200],
          );
        },
      ),
    );
  }
}

class PondDetailpageUiUI extends StatelessWidget {
  const PondDetailpageUiUI({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondDetailpageUiLogic>(context, listen: true);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          /// Feed Section
          FeedUi(),
          const SizedBox(height: 10),

          /// Header Jadwal Pakan
          Card(
            color: GlobalVar.backgroundColor,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        logic.isAddingSchedule
                            ? 'Tambah Jadwal'
                            : 'Jadwal Pakan',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: GlobalVar.primaryColor,
                        child: IconButton(
                          icon: logic.isFetchingFeedDetail
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Icon(
                                  logic.isAddingSchedule
                                      ? Icons.arrow_back
                                      : Icons.add,
                                  color: GlobalVar.backgroundColor,
                                ),
                          onPressed: logic.isFetchingFeedDetail
                              ? null
                              : () => logic.toggleScheduleForm(),
                          tooltip: logic.isAddingSchedule
                              ? 'Back to Schedule List'
                              : 'Add Schedule',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: logic.isAddingSchedule
                        ? const AddScheduleUI(key: ValueKey('addForm'))
                        : const ScheduleListUI(key: ValueKey('listView')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          /// Real-time Monitoring pakai Consumer
          Consumer<PondDetailpageUiLogic>(
            builder: (context, pondLogic, _) {
              if (pondLogic.sensorsThreshold == null) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              return RealTimeMonitoringUI(
                sensorsThreshold: pondLogic.sensorsThreshold,
              );
            },
          ),
          const SizedBox(height: 10),

          /// Cultivation Cycle Information
          CycleUI(),
          const SizedBox(height: 10),

          /// Feed Settings Section — langsung tanpa _buildCard
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Pengaturan Pakan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Logger.info(
                      "FeedSettings",
                      "Kalibrasi Berat Pakan clicked",
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Kalibrasi Berat Pakan'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    Logger.info("FeedSettings", "Tambah Berat Pakan clicked");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Tambah Berat Pakan'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    Logger.info("FeedSettings", "Reset Berat Pakan clicked");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Reset Berat Pakan'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class PondDetailpageUiLogic extends ChangeNotifier {
  // ========================== State ==========================

  Map<String, dynamic>? pondDetailData;
  Map<String, dynamic>? sensorsThreshold;

  bool isAddingSchedule = false;
  bool isFetchingFeedDetail = false;

  // ===================== Public Interface ====================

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

  /// Navigates back to the pond list page
  void _toPondListPage() {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  /// Handles the "Feed Now" action
  void giveFeedNow() {
    Logger.debug("PondDetailpageUiLogic: giveFeedNow() called.");
    // TODO: Implement feed dispensing logic
  }

  /// Initializes the page data
  void init(int pondId) async {
    if (pondId <= 0) return;

    notifyListeners();

    await Future.wait([_getPondDetail(pondId)]);

    notifyListeners();
  }

  /// Toggles between schedule list and add schedule form
  void toggleScheduleForm() {
    isAddingSchedule = !isAddingSchedule;
    notifyListeners();
  }

  // ===================== API =======================

  // ---------------  POND DETAIL -------------------//
  // ---------------  POND DETAIL -------------------//
  Future<void> _getPondDetail(int pondIdParam) async {
    try {
      final params = {"pond_id": pondIdParam};
      final response = await RequestHelper.mainProcess(
        processName: "get_pond_detail",
        params: params,
      );

      Logger.debug("_getPondDetail", "params: $params");
      Logger.debug("_getPondDetail", "response: $response");

      final errorCode = response['error_code'] ?? "500";
      final payload = response['payload'];

      // Jika gagal, tampilkan pop-up error
      if (response["status"] != "success" || payload == null) {
        Logger.debug("_getPondDetail", "ErrorCode: $errorCode");
        HandleProcessResponse(errorCode, "Gagal mendapatkan detail kolam");
        return;
      }

      // Jika sukses, ambil detail kolam
      pondDetailData = Map<String, dynamic>.from(payload['pond_detail'] ?? {});
      Logger.debug("_getPondDetail - pondDetailData: ", pondDetailData);

      final thresholdKeys = [
        "current_min_th",
        "current_max_th",
        "ph_min_th",
        "ph_max_th",
        "temperature_min_th",
        "temperature_max_th",
      ];
      // ✅ Periksa null safety → kalau ada null langsung throw
      for (final key in thresholdKeys) {
        if (pondDetailData?[key] == null) {
          Logger.debug("_getPondDetail", "Threshold $key is null!");
          throw Exception("Nilai threshold $key tidak boleh null");
        }
      }

      sensorsThreshold = {
        for (final key in thresholdKeys) key: pondDetailData?[key],
      };
      

      Logger.debug("_getPondDetail - sensorsThreshold: ", sensorsThreshold);

      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.debug("_getPondDetail", "Exception: $e\nStackTrace: $stackTrace");
      HandleProcessResponse("500", "Gagal mendaptkan detail kolam");
    }
  }

  /* process: verify_challenge_response

    payload: {
    "status": "success",
    "pond_detail": {
      "id": 101,
      "name": "Kolam Ikan Lele",
      "status": 1,
      "address": "Jl. Raya Kolam No. 5, Bandung",
      "last_timestamp": 1694179200,
      "data": {
      },
      "province_id": 32,
      "province_name": "Jawa Barat",
      "city_id": 3273,
      "city_name": "Bandung",
      "current_min_th": 5.0,
      "current_max_th": 10.0,
      "ph_min_th": 6.5,
      "ph_max_th": 8.0,
      "temperature_min_th": 25.0,
      "temperature_max_th": 30.0
    }
  }
  */

  /* ---------------  POP UP INFO BOX --------------------- */

  VoidCallback? _onRefreshUI;

  void setRefreshCallback(VoidCallback callback) {
    _onRefreshUI = callback;
  }

  void HandleProcessResponse(String code, String message) {
    String title;
    String defaultMsg;
    String status;

    switch (code) {
      case "000":
        title = "Sukses";
        defaultMsg = "Proses berhasil";
        status = "success";
        break;

      case "409":
        title = "Conflict";
        defaultMsg = "Terjadi konflik data";
        status = "error";
        break;

      case "401":
        title = "Unauthorized";
        defaultMsg = "Gagal terotorisasi";
        status = "error";
        break;

      case "403":
        title = "Akses Ditolak";
        defaultMsg = "Anda tidak memiliki akses";
        status = "error";
        break;

      case "400":
        title = "Bad Request";
        defaultMsg = "Input tidak valid";
        status = "warning";
        break;

      case "500":
        title = "Kesalahan Server";
        defaultMsg = "Terjadi kesalahan pada server";
        status = "error";
        break;

      default:
        title = "Informasi";
        defaultMsg = "Terjadi kesalahan tidak dikenal";
        status = "info";
        break;
    }

    // Panggil popup
    _showProcessPopup(title, message.isNotEmpty ? message : defaultMsg, status);
  }

  /// Fungsi untuk memunculkan popup sesuai status
  void _showProcessPopup(String title, String message, String status) {
    Logger.debug(
      "_showProcessPopup",
      "title: $title | message: $message | status: $status",
    );

    // Update GlobalVar untuk PopUpInfoBox
    GlobalVar.status = status; // success / error / warning / info
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message;
    GlobalVar.popUpInfoBoxVisible = true;

    // Rebuild UI agar popup tampil
    if (_onRefreshUI != null) {
      _onRefreshUI!();
    } else {
      safeNotifyListeners();
    }
  }

  /* --------------- POPUP CONFIRMATION BOX --------------------- */

  void HandleConfirmation({
    required String title,
    required String message,
    required String status,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    Logger.debug(
      "handleConfirmation",
      "title: $title - message: $message - status: $status",
    );

    GlobalVar.confirmationTitle = title;
    GlobalVar.confirmationMessage = message;
    GlobalVar.confirmationStatus = status;
    GlobalVar.onConfirmCallback = onConfirm;
    GlobalVar.onCancelCallback = onCancel;
    GlobalVar.popUpConfirmationBoxVisible = true;

    safeNotifyListeners();
  }
}
