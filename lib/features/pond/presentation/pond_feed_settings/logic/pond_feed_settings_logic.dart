import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_repository.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/ui/pond_feed_add_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/ui/pond_feed_calibration_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/ui/pond_feed_change_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedSettingsLogic with ChangeNotifier {
  final className = "[PondFeedSettingsLogic]";

  // ================= State =================
  final Map<String, dynamic> currPondData;
  BuildContext? _currentContext;
  bool _isLoading = false;

  PondFeedSettingsLogic({required this.currPondData});

  // ================= Getters =================
  bool get isLoading => _isLoading;

  // ================ Helper =================
  void setContext(BuildContext context) {
    _currentContext = context;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      LoadingSpinnerLogic.show();
    } else {
      LoadingSpinnerLogic.hide();
    }
    notifyListeners();
  }

  void showPopup({
    required String status,
    required String title,
    required String message,
  }) {
    if (_currentContext == null) return;
    _currentContext!.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  void showConfirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String confirmText = "Ya",
  }) {
    if (_currentContext == null) return;
    _currentContext!.read<PopupConfirmLogic>().show(
      title: title,
      message: message,
      onConfirm: onConfirm,
      confirmText: confirmText,
    );
  }

  // ================= Navigation =================
  void _refreshParent() {
    if (_currentContext != null) {
      Logger.info(className, "Data berubah, merefresh halaman Detail Kolam (Silent Mode)...");

      final pondId = int.tryParse(currPondData['id'].toString()) ?? 0;

      if (pondId != 0) {
        Provider.of<PondDetailLogic>(
          _currentContext!,
          listen: false,
        ).getPondDetail(pondId, isBackground: true); // 👈 TAMBAHKAN parameter ini
      }
    }
  }
  // alat abntu cek
  // void _refreshParent() {
  //   if (_currentContext != null) {
  //     Logger.info(className, " CCTV 4: Masuk ke _refreshParent. Context ada."); // 👈 Log Baru
      
  //     final pondId = int.tryParse(currPondData['id'].toString()) ?? 0;
  //     Logger.info(className, " CCTV 5: Pond ID yang akan direfresh: $pondId"); // 👈 Log Baru
      
  //     if (pondId != 0) {
  //       Provider.of<PondDetailLogic>(
  //         _currentContext!,
  //         listen: false,
  //       ).getPondDetail(pondId);
  //       Logger.info(className, " CCTV 6: Perintah getPondDetail dikirim!"); // 👈 Log Baru
  //     }
  //   } else {
  //     Logger.error(className, " CCTV 4: Context NULL, gagal refresh!"); // 👈 Log Baru
  //   }
  // }


  void navigateToCalibration() {
    if (_currentContext == null) return;
    Navigator.push(
      _currentContext!,
      MaterialPageRoute(
        builder: (context) => PondFeedCalibrationUi(logic: this),
      ),
    ).then((value) {
      if (value == true) {
        // 👇 TAMBAHKAN DELAY 500ms (Setengah detik)
        // Biarkan animasi tutup popup selesai dulu, baru refresh data
        Future.delayed(const Duration(milliseconds: 500), () {
          _refreshParent();
        });
      }
    });
  }

void navigateToChangeFeed() {
    if (_currentContext == null) return;
    Navigator.push(
      _currentContext!,
      MaterialPageRoute(builder: (context) => PondFeedChangeUi(logic: this)),
    ).then((value) {
      if (value == true) {
        // 👇 TAMBAHKAN DELAY DI SINI JUGA
        Future.delayed(const Duration(milliseconds: 500), () {
          _refreshParent();
        });
      }
    });
  }
  // void navigateToChangeFeed() {
  //   if (_currentContext == null) return;
    
  //   Logger.info(className, " CCTV 1: Membuka halaman Ganti Pakan..."); // 👈 Log Baru

  //   Navigator.push(
  //     _currentContext!,
  //     MaterialPageRoute(builder: (context) => PondFeedChangeUi(logic: this)),
  //   ).then((value) {
  //     // 👇👇 LOG BARU 👇👇
  //     Logger.info(className, " CCTV 2: Halaman ditutup. Nilai value: $value"); 
      
  //     if (value == true) {
  //       Logger.info(className, " CCTV 3: Value true, memanggil _refreshParent()...");
  //       _refreshParent();
  //     } else {
  //       Logger.warning(className, " CCTV 3: Value bukan true, refresh tidak dipanggil.");
  //     }
  //   });
  // }
void navigateToAddFeed() {
    if (_currentContext == null) return;
    Navigator.push(
      _currentContext!,
      MaterialPageRoute(builder: (context) => PondFeedAddUi(logic: this)),
    ).then((value) {
      if (value == true) {
        // 👇 TAMBAHKAN DELAY DI SINI JUGA
        Future.delayed(const Duration(milliseconds: 500), () {
          _refreshParent();
        });
      }
    });
  }

  // ================= Business Logic =================

  // ================= Business Logic =================
  final repo = FeedRepository(ApiMainService());

  // 1. Calibration
  Future<void> calibrateFeed() async {
    // Trigger dispense for calibration
    _setLoading(true);
    try {
      Logger.debug(className, "Calibrating feed (dispense)...");
      // Simulate API call for dispense trigger (not yet implemented in backend)
      await Future.delayed(const Duration(milliseconds: 1500));

      showPopup(
        status: "success",
        title: "Berhasil",
        message:
            "Pakan berhasil dikeluarkan. Silakan timbang dan masukkan hasilnya.",
      );
    } catch (e) {
      Logger.error(className, "Calibration error: $e");
      showPopup(
        status: "error",
        title: "Gagal",
        message: "Gagal melakukan kalibrasi.",
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveCalibration(double weight) async {
    _setLoading(true);
    try {
      Logger.debug(className, "Saving calibration: $weight gram");

      final unitId = int.tryParse(currPondData['id'].toString()) ?? 0;
      if (unitId == 0) throw Exception("Invalid Unit ID");

      await repo.updateFeedData(unitId: unitId, dispenseWeight: weight);

      Navigator.pop(_currentContext!, true); // Close page
      showPopup(
        status: "success",
        title: "Berhasil",
        message: "Kalibrasi berhasil disimpan.",
      );
    } catch (e) {
      Logger.error(className, "Save calibration error: $e");
      showPopup(
        status: "error",
        title: "Gagal",
        message: "Gagal menyimpan kalibrasi.",
      );
    } finally {
      _setLoading(false);
    }
  }

  // 2. Change Feed (Reset/Set)
  Future<void> changeFeed(double newWeight) async {
    _setLoading(true);
    try {
      Logger.debug(className, "Changing feed to: $newWeight kg");

      final unitId = int.tryParse(currPondData['id'].toString()) ?? 0;
      if (unitId == 0) throw Exception("Invalid Unit ID");

      await repo.updateFeedData(
        unitId: unitId,
        currentFeedWeight: newWeight,
        feedCapacity:
            newWeight, // Assuming changing feed resets capacity to the new bag size
      );

      // Tambahkan koma dan true
    Navigator.pop(_currentContext!, true); // Close page
      showPopup(
        status: "success",
        title: "Berhasil",
        message: "Berat pakan berhasil diubah.",
      );
    } catch (e) {
      Logger.error(className, "Change feed error: $e");
      showPopup(
        status: "error",
        title: "Gagal",
        message: "Gagal mengubah berat pakan.",
      );
    } finally {
      _setLoading(false);
    }
  }

  // 3. Add Feed
  Future<void> addFeed(double addedWeight) async {
    _setLoading(true);
    try {
      Logger.debug(className, "Adding feed: $addedWeight kg");

      final unitId = int.tryParse(currPondData['id'].toString()) ?? 0;
      if (unitId == 0) throw Exception("Invalid Unit ID");

      final current =
          double.tryParse(currPondData['current_feed_weight'].toString()) ?? 0;
      final newTotal = current + addedWeight;

      await repo.updateFeedData(unitId: unitId, currentFeedWeight: newTotal);

      // Tambahkan koma dan true
    Navigator.pop(_currentContext!, true); // Close page
      showPopup(
        status: "success",
        title: "Berhasil",
        message: "Berat pakan berhasil ditambahkan.",
      );
    } catch (e) {
      Logger.error(className, "Add feed error: $e");
      showPopup(
        status: "error",
        title: "Gagal",
        message: "Gagal menambahkan berat pakan.",
      );
    } finally {
      _setLoading(false);
    }
  }
}
