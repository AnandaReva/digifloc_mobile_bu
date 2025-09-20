import 'dart:async';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleAddDataLogic with ChangeNotifier {
  final className = "[PondFeedScheduleAddDataLogic]";

  final TextEditingController descriptionController = TextEditingController();

  PondModel? pondModel;

  bool _isAddingSchedule = false;
  bool get isAddingSchedule => _isAddingSchedule;

  TimeOfDay? selectedTime;
  late double dispensePerWeight;
  late double currentWeight;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  BuildContext? _currentContext;
  bool _isDisposed = false;

  PondFeedScheduleAddDataLogic();

  // ================= Helper =================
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
  void showPopup(String status, String title, String message) {
    if (_currentContext == null) {
      Logger.warning("$className - showPopup", "Context null, skip showPopup");
      return;
    }
    _currentContext!.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  // === POPUP CONFIRM ===
  Future<bool> showConfirm(String title, String message) async {
    if (_currentContext == null) {
      Logger.warning("$className - showConfirm", "Context null, skip confirm");
      return false;
    }

    final completer = Completer<bool>();

    _currentContext!.read<PopupConfirmLogic>().show(
      title: title,
      message: message,
      confirmText: "Ya",
      onConfirm: () => completer.complete(true),
      onCancel: () => completer.complete(false),
    );

    return completer.future;
  }

  // === LOADING SPINNER ===
  void showLoading() => LoadingSpinnerLogic.show();
  void hideLoading() => LoadingSpinnerLogic.hide();

  // ================= Initialization =================
  void init(BuildContext context, PondModel pond) {
    _currentContext = context;
    pondModel = pond;

    dispensePerWeight = pondModel!.dispenseWeight;
    currentWeight = pondModel!.currentFeedWeight > 0
        ? pondModel!.currentFeedWeight
        : dispensePerWeight;

    Logger.debug(
      "$className - init",
      "Initialized with pondId=${pondModel!.id}",
    );
    safeNotifyListeners();
  }

  // ================= UI Logic =================
  void updateSelectedTime(TimeOfDay time) {
    selectedTime = time;
    safeNotifyListeners();
  }

  void incrementWeight() {
    currentWeight += dispensePerWeight;
    safeNotifyListeners();
  }

  void decrementWeight() {
    if (currentWeight > dispensePerWeight) {
      currentWeight -= dispensePerWeight;
      safeNotifyListeners();
    }
  }

  void updateDescription(String value) {
    descriptionController.text = value;
    safeNotifyListeners();
  }

  // ================= Validation =================
  bool validateForm() {
    if (selectedTime == null) {
      showPopup("error", "Validasi", "Waktu jadwal harus dipilih");
      return false;
    }

    if (!validateDescription(descriptionController.text)) {
      showPopup("error", "Validasi", "Deskripsi maksimal 50 karakter");
      return false;
    }

    if (pondModel == null || pondModel!.id <= 0) {
      showPopup("error", "Data Tidak Valid", "Kolam tidak valid");
      return false;
    }

    return true;
  }

  bool validateDescription(String value) => value.trim().length <= 50;

  // ================= Business Logic =================
  Future<void> handleSave(VoidCallback onRefreshSchedules) async {
    if (!validateForm()) return;

    final scheduleData = {
      "schedule": formatSchedule(selectedTime!),
      "scheduledFeedWeight": parseScheduledFeedWeight(currentWeight),
      "description": descriptionController.text.trim(),
    };

    final confirmed = await showConfirm(
      "Konfirmasi Tambah",
      "Apakah kamu yakin ingin menambahkan jadwal pakan ini?\n\n"
          "Waktu: ${scheduleData['schedule']}\n"
          "Berat Pakan: ${scheduleData['scheduledFeedWeight']} kg\n"
          "Deskripsi: ${scheduleData['description']}",
    );

    if (!confirmed) return;

    final success = await _addScheduleData(
      unitId: pondModel!.id,
      schedule: scheduleData["schedule"]!,
      scheduledFeedWeight: scheduleData["scheduledFeedWeight"]!,
      description: scheduleData["description"]!,
    );

    if (success) {
      onRefreshSchedules();
      Navigator.of(_currentContext!).pop(); // balik ke list
    }
  }

  // ================= Helper Methods =================
  dynamic parseScheduledFeedWeight(double value) =>
      (value % 1 == 0) ? value.toInt() : value;

  String formatSchedule(TimeOfDay time) =>
      "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";

  // ================= API Methods =================
  Future<bool> _addScheduleData({
    required int unitId,
    required String schedule,
    required dynamic scheduledFeedWeight,
    required String description,
  }) async {
    _isAddingSchedule = true;
    safeNotifyListeners();
    showLoading();

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);

      final response = await repo.addScheduleData(
        unitId: unitId,
        schedule: schedule,
        scheduledFeedWeight: scheduledFeedWeight,
        description: description,
      );

      final payload = response['payload'];
      final errorCode = response["error_code"];

      if (payload?["status"] != "success") {
        if (errorCode == "409") {
          showPopup(
            "error",
            "Gagal",
            "Jadwal terlalu dekat dengan jadwal lain",
          );
        } else {
          showPopup("error", "Gagal", "Gagal menambahkan jadwal pakan");
        }
        return false;
      }

      showPopup("success", "Berhasil", "Jadwal pakan berhasil ditambahkan");
      return true;
    } catch (e, stack) {
      Logger.error("$className - _addScheduleData", "Exception: $e\n$stack");
      showPopup("error", "Kesalahan", "Terjadi kesalahan pada sistem");
      return false;
    } finally {
      _isAddingSchedule = false;
      hideLoading();
      safeNotifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    descriptionController.dispose();
    super.dispose();
  }
}
