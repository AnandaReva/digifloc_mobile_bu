import 'dart:async';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/repository/main/notification_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_list_model.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleAddDataLogic with ChangeNotifier {
  final className = "[PondFeedScheduleAddDataLogic]";

  final TextEditingController descriptionController = TextEditingController();
  final repo = NotificationRepository(ApiMainService());

  final Map<String, dynamic> currPondData;
  PondFeedScheduleListModel state = PondFeedScheduleListModel();

  bool _isDisposed = false;
  bool _isInitialized = false;
  BuildContext? _currentContext;

  final PopupInfoLogic popupInfoLogic;
  final PopupConfirmLogic popupConfirmLogic;

  bool isAddingSchedule = false;

  TimeOfDay? selectedTime;

  double currentWeight = 0.0;

  String errorMessage = '';

  //final VoidCallback onRefreshSchedules;

  PondFeedScheduleAddDataLogic(
    this.currPondData,
    this.popupInfoLogic,
    this.popupConfirmLogic,
    // this.onRefreshSchedules,
  );

  // ================= Initialization =================
  Future<void> init(BuildContext context) async {
    Logger.debug("$className - init", "START - context: $context");

    if (_isInitialized) {
      Logger.info("$className - init", "Already initialized, skipping init()");
      return;
    }

    _isInitialized = true;
    _currentContext = context;
    Logger.debug("$className - init", "Context stored: $_currentContext");

    // ambil dari map
    final currentFeedWeight = (currPondData['current_feed_weight'] ?? 0)
        .toDouble();
    final dispenseWeight = (currPondData['dispense_weight'] ?? 0).toDouble();

    // inisialisasi currentWeight default minimal = dispense
    currentWeight = dispenseWeight;
    Logger.debug(
      "$className - init",
      "currentWeight initialized: $currentWeight",
    );

    // validasi kalau pakan kurang
    if (currentFeedWeight < dispenseWeight) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showPopup(
          status: "warning",
          title: "Pakan Kosong",
          message: "Isi pakan dahulu sebelum membuat jadwal.",
          caller: "init",
        );
      });
    }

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

  // ================= UI Logic =================
  void updateSelectedTime(TimeOfDay time) {
    selectedTime = time;
    safeNotifyListeners();
  }

  void incrementWeight() {
    final dispense = (currPondData['dispense_weight'] ?? 0).toDouble();
    final maxFeed = (currPondData['current_feed_weight'] ?? 0).toDouble();

    final calculated = currentWeight + dispense;

    if (calculated > maxFeed) {
      showPopup(
        status: "warning",
        title: "Peringatan",
        message: "Jumlah pakan melebihi stok tersedia",
      );
      return;
    }

    currentWeight = calculated;
    safeNotifyListeners();
  }

  void decrementWeight() {
    final dispense = (currPondData['dispense_weight'] ?? 0).toDouble();

    if (currentWeight > dispense) {
      currentWeight -= dispense;

      // kalau hasilnya kurang dari dispense, paksa ke dispense
      if (currentWeight < dispense) {
        currentWeight = dispense;
      }
    } else {
      // minimal 1 kali takaran
      currentWeight = dispense;
    }

    safeNotifyListeners();
  }

  void updateDescription(String value) {
    safeNotifyListeners();
  }

  Future<void> showTimePickerDialog() async {
    if (_currentContext == null) {
      Logger.error("$className - showTimePickerDialog", "Context is null");
      return;
    }

    final TimeOfDay? picked = await showTimePicker(
      context: _currentContext!,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      selectedTime = picked;
      Logger.debug(className, "Selected time updated: $selectedTime");
      safeNotifyListeners();
    }
  }

  String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // ================= Validation =================
  bool validateForm() {
    if (selectedTime == null) {
      showPopup(
        status: "warning",
        title: "Validasi",
        message: "Waktu jadwal harus dipilih",
        caller: "_validateForm",
      );
      return false;
    }

    if (!validateDescription(descriptionController.text)) {
      showPopup(
        status: "warning",
        title: "Validasi",
        message: "deskripsi maksimal 50 karakter",
        caller: "_validateForm",
      );
      return false;
    }

    if (currPondData['id'] == null || currPondData['id'] <= 0) {
      showPopup(
        status: "warning",
        title: "Validasi",
        message: "Kolam tidak valid",
        caller: "_validateForm",
      );
      return false;
    }

    return true;
  }

  bool validateDescription(String value) => value.trim().length <= 50;

  // ================= Business Logic =================
  Future<void> handleSave() async {
    if (!validateForm()) return;

    final String schedule = formatSchedule(selectedTime!);
    final String description = descriptionController.text.trim();

    showConfirm(
      title: "Konfirmasi Tambah",
      message:
          "Tambah jadwal pakan ini?\n\n"
          "Waktu: $schedule\n"
          "Berat Pakan: $currentWeight kg\n"
          "Deskripsi: $description",
      confirmText: 'Ya',
      onConfirm: () async {
        await addPondScheduleData(
          pondId: currPondData["id"] as int,
          schedule: schedule,
          scheduledFeedWeight: currentWeight, // tetap double ke backend
          description: description,
          onError: (code, message) {
            showPopup(
              status: "error",
              title: "Gagal Menambahkan Jadwal",
              message: message,
            );
          },
          onSuccess: () {
            showPopup(
              status: "success",
              title: "Berhasil Menambahkan Jadwal Pakan",
              message: "Jadwal pakan berhasil ditambahkan",
            );

            // 🔹 reset semua value
            selectedTime = null;
            currentWeight = 0;
            descriptionController.clear();

            // kalau ada state pakai provider / ChangeNotifier
            safeNotifyListeners();
          },
        );
      },
    );
  }

  /*   resetScheDuleData ()(
    currentWeight = 0;
  
  ) */

  Future<bool> addPondScheduleData({
    required int pondId,
    required String schedule,
    required double scheduledFeedWeight,
    required String description,
    required Function(String code, String message) onError,
    required Function() onSuccess,
  }) async {
    LoadingSpinnerLogic.show();

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);

      final response = await repo.addScheduleData(
        unitId: pondId,
        schedule: schedule,
        scheduledFeedWeight: scheduledFeedWeight,
        description: description,
      );

      final errorCode = response["error_code"];
      final payload = response["payload"];

      if (payload == null || payload["status"] != "success") {
        if (errorCode == "409") {
          onError("409", "Jadwal terlalu dekat dengan jadwal lain");
        } else {
          onError(errorCode ?? "500", "Gagal menambahkan jadwal pakan");
        }
        return false;
      }

      onSuccess(); // bisa dipakai untuk trigger getScheduleList()
      return true;
    } catch (e, stack) {
      Logger.error("PondFeedScheduleAddDataLogic", "Exception: $e\n$stack");
      onError("500", "Terjadi kesalahan pada sistem");
      return false;
    } finally {
      LoadingSpinnerLogic.hide();
    }
  }

  // ================= Helper Methods =================
  String formatSchedule(TimeOfDay time) =>
      "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";

  /*  dynamic normalizeWeight(double value) {
  if (value % 1 == 0) {
    return value.toInt(); // biar JSON encoder kirim 3, bukan 3.0
  }
  return value;
} */
}
