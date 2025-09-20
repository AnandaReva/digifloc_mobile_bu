import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:flutter/material.dart';

class PondFeedScheduleAddDataLogic with ChangeNotifier {
  final TextEditingController descriptionController = TextEditingController();

  PondModel? pondModel;
  bool _isAddingSchedule = false;
  bool get isAddingSchedule => _isAddingSchedule;

  TimeOfDay? selectedTime;
  late double dispensePerWeight;
  late double currentWeight;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // ================= Callbacks =================
  final Function() onNavigateBack;
  final Function() onRefreshSchedules;
  final void Function(String status, String title, String message) onShowPopupInfo;
  final Future<bool> Function(String title, String message) onShowConfirmPopup;

  // ================= Constructor =================
  PondFeedScheduleAddDataLogic({
    required this.onNavigateBack,
    required this.onRefreshSchedules,
    required this.onShowPopupInfo,
    required this.onShowConfirmPopup,
  }) {
    Logger.debug("[PondFeedScheduleAddDataLogic] - Constructor", "Logic instance created");
  }

  // ================= Initialization =================
  void init() {
    Logger.debug("[PondFeedScheduleAddDataLogic] - init", "START - pond: ${pondModel?.toJson()}");
    
    Logger.debug("[PondFeedScheduleAddDataLogic] - init", "STATE CHANGE - pondModel set: ${pondModel?.id}");

    dispensePerWeight = pondModel!.dispenseWeight;
    currentWeight = pondModel!.currentFeedWeight > 0
        ? pondModel!.currentFeedWeight
        : dispensePerWeight;

    Logger.debug("[PondFeedScheduleAddDataLogic] - init", """
    INITIAL VALUES SET:
    - dispensePerWeight: $dispensePerWeight
    - currentWeight: $currentWeight
    """);

    notifyListeners();
    Logger.debug("[PondFeedScheduleAddDataLogic] - init", "Listeners notified after initialization");
    Logger.info("[PondFeedScheduleAddDataLogic] - init", "SUCCESS - Logic initialized for pond: ${pondModel?.id}");
  }

  // ================= UI Logic =================
  void updateSelectedTime(TimeOfDay time) {
    Logger.debug("[PondFeedScheduleAddDataLogic] - updateSelectedTime", 
        "STATE CHANGE - selectedTime: $selectedTime -> $time");
    
    selectedTime = time;
    Logger.debug("[PondFeedScheduleAddDataLogic] - updateSelectedTime", "Selected time updated to: $time");

    notifyListeners();
    Logger.debug("[PondFeedScheduleAddDataLogic] - updateSelectedTime", "Listeners notified");
  }

  void incrementWeight() {
    Logger.debug("[PondFeedScheduleAddDataLogic] - incrementWeight", 
        "ACTION - currentWeight: $currentWeight, incrementBy: $dispensePerWeight");
    
    currentWeight += dispensePerWeight;
    Logger.debug("[PondFeedScheduleAddDataLogic] - incrementWeight", 
        "STATE CHANGE - currentWeight: ${currentWeight - dispensePerWeight} -> $currentWeight");

    notifyListeners();
    Logger.debug("[PondFeedScheduleAddDataLogic] - incrementWeight", "Listeners notified");
  }

  void decrementWeight() {
    Logger.debug("[PondFeedScheduleAddDataLogic] - decrementWeight", 
        "ACTION - currentWeight: $currentWeight, decrementBy: $dispensePerWeight");
    
    if (currentWeight > dispensePerWeight) {
      currentWeight -= dispensePerWeight;
      Logger.debug("[PondFeedScheduleAddDataLogic] - decrementWeight", 
          "STATE CHANGE - currentWeight: ${currentWeight + dispensePerWeight} -> $currentWeight");
      
      notifyListeners();
      Logger.debug("[PondFeedScheduleAddDataLogic] - decrementWeight", "Listeners notified");
    } else {
      Logger.debug("[PondFeedScheduleAddDataLogic] - decrementWeight", 
          "SKIPPED - Cannot decrement below dispensePerWeight ($dispensePerWeight)");
    }
  }

  void updateDescription(String value) {
    Logger.debug("[PondFeedScheduleAddDataLogic] - updateDescription", 
        "ACTION - description: '${descriptionController.text}' -> '$value'");
    
    descriptionController.text = value;
    Logger.debug("[PondFeedScheduleAddDataLogic] - updateDescription", "Description updated");

    notifyListeners();
    Logger.debug("[PondFeedScheduleAddDataLogic] - updateDescription", "Listeners notified");
  }

  // ================= Validation =================
  bool validateForm() {
    Logger.debug("[PondFeedScheduleAddDataLogic] - validateForm", "START - Validating form inputs");
    
    if (selectedTime == null) {
      Logger.warning("[PondFeedScheduleAddDataLogic] - validateForm", "VALIDATION FAILED - No time selected");
      onShowPopupInfo("error", "Validasi", "Waktu jadwal harus dipilih");
      return false;
    }

    if (!validateDescription(descriptionController.text)) {
      Logger.warning("[PondFeedScheduleAddDataLogic] - validateForm", 
          "VALIDATION FAILED - Description too long: ${descriptionController.text.length} characters");
      onShowPopupInfo("error", "Validasi", "Deskripsi maksimal 50 karakter");
      return false;
    }

    if (pondModel == null || pondModel!.id <= 0) {
      Logger.warning("[PondFeedScheduleAddDataLogic] - validateForm", 
          "VALIDATION FAILED - Invalid pondModel: ${pondModel?.id}");
      onShowPopupInfo("error", "Data Tidak Valid", "Kolam tidak valid");
      return false;
    }

    Logger.debug("[PondFeedScheduleAddDataLogic] - validateForm", "SUCCESS - Form validation passed");
    return true;
  }

  bool validateDescription(String value) {
    final isValid = value.trim().length <= 50;
    Logger.debug("[PondFeedScheduleAddDataLogic] - validateDescription", 
        "VALIDATION - value: '$value' (${value.length} chars), valid: $isValid");
    return isValid;
  }

  // ================= Business Logic =================
  Future<void> handleSave() async {
    Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "START - Handling save operation");
    
    if (!validateForm()) {
      Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "ABORTED - Form validation failed");
      return;
    }

    final scheduleData = {
      "schedule": formatSchedule(selectedTime!),
      "scheduledFeedWeight": parseScheduledFeedWeight(currentWeight),
      "description": descriptionController.text.trim(),
    };

    Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", """
    SCHEDULE DATA PREPARED:
    - schedule: ${scheduleData['schedule']}
    - scheduledFeedWeight: ${scheduleData['scheduledFeedWeight']}
    - description: '${scheduleData['description']}'
    """);

    // Tampilkan popup konfirmasi menggunakan callback
    Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "Showing confirmation popup");
    final confirmed = await onShowConfirmPopup(
      "Konfirmasi Tambah",
      "Apakah kamu yakin ingin menambahkan jadwal pakan ini?\n\n"
      "Waktu: ${scheduleData['schedule']}\n"
      "Berat Pakan: ${scheduleData['scheduledFeedWeight']} kg\n"
      "Deskripsi: ${scheduleData['description']}",
    );

    Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "Confirmation result: $confirmed");
    
    if (!confirmed) {
      Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "ABORTED - User cancelled operation");
      return;
    }

    Logger.info("[PondFeedScheduleAddDataLogic] - handleSave", "Proceeding with schedule addition");
    final success = await _addScheduleData(
      unitId: pondModel!.id,
      schedule: scheduleData["schedule"]!,
      scheduledFeedWeight: scheduleData["scheduledFeedWeight"]!,
      description: scheduleData["description"]!,
    );

    Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "API call result: $success");
    
    if (success) {
      Logger.info("[PondFeedScheduleAddDataLogic] - handleSave", "SUCCESS - Schedule added, navigating back");
      onNavigateBack();
      onRefreshSchedules();
    } else {
      Logger.warning("[PondFeedScheduleAddDataLogic] - handleSave", "FAILED - Schedule addition failed");
    }

    Logger.debug("[PondFeedScheduleAddDataLogic] - handleSave", "END");
  }

  // ================= Helper Methods =================
  dynamic parseScheduledFeedWeight(double value) {
    final parsedValue = (value % 1 == 0) ? value.toInt() : value;
    Logger.debug("[PondFeedScheduleAddDataLogic] - parseScheduledFeedWeight", 
        "PARSING - value: $value, parsed: $parsedValue (type: ${parsedValue.runtimeType})");
    return parsedValue;
  }

  String formatSchedule(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final formatted = "$hour:$minute";
    
    Logger.debug("[PondFeedScheduleAddDataLogic] - formatSchedule", 
        "FORMATTING - time: $time, formatted: $formatted");
    
    return formatted;
  }

  // ================= API Methods =================
  Future<bool> _addScheduleData({
    required int unitId,
    required String schedule,
    required dynamic scheduledFeedWeight,
    required String description,
  }) async {
    Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", """
    START - API Call Parameters:
    - unitId: $unitId
    - schedule: $schedule
    - scheduledFeedWeight: $scheduledFeedWeight (type: ${scheduledFeedWeight.runtimeType})
    - description: '$description'
    """);

    _isAddingSchedule = true;
    _errorMessage = '';
    Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", 
        "STATE CHANGE - isAddingSchedule: false -> true");
    
    notifyListeners();
    Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", "Listeners notified - loading started");

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);

      Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", "Calling repository method");
      final response = await repo.addScheduleData(
        unitId: unitId,
        schedule: schedule,
        scheduledFeedWeight: scheduledFeedWeight,
        description: description,
      );

      Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", """
      API RESPONSE RECEIVED:
      - error_code: ${response["error_code"]}
      - payload: ${response['payload']}
      """);

      final payload = response['payload'];
      final errorCode = response["error_code"];

      if (payload?["status"] != "success") {
        String message = "Gagal menambahkan jadwal pakan";
        if (errorCode == "409") {
          message = "Jadwal terlalu dekat dengan jadwal lain";
          Logger.warning("[PondFeedScheduleAddDataLogic] - _addScheduleData", 
              "API ERROR - Schedule conflict (error_code: 409)");
        } else {
          Logger.warning("[PondFeedScheduleAddDataLogic] - _addScheduleData", 
              "API ERROR - Unknown error (error_code: $errorCode)");
        }

        onShowPopupInfo("error", "Gagal", message);
        return false;
      }

      Logger.info("[PondFeedScheduleAddDataLogic] - _addScheduleData", 
          "SUCCESS - Schedule added successfully");
      onShowPopupInfo("success", "Berhasil", "Jadwal pakan berhasil ditambahkan");
      return true;
      
    } catch (e, stackTrace) {
      Logger.error("[PondFeedScheduleAddDataLogic] - _addScheduleData", """
      EXCEPTION - Error: $e
      StackTrace: $stackTrace
      """);
      
      onShowPopupInfo("error", "Kesalahan", "Terjadi kesalahan pada sistem");
      return false;
      
    } finally {
      _isAddingSchedule = false;
      Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", 
          "STATE CHANGE - isAddingSchedule: true -> false");
      
      notifyListeners();
      Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", "Listeners notified - loading finished");
      Logger.debug("[PondFeedScheduleAddDataLogic] - _addScheduleData", "END");
    }
  }

  // ================= Utility Methods =================
  void logCurrentState() {
    Logger.debug("[PondFeedScheduleAddDataLogic] - logCurrentState", """
    CURRENT STATE:
    - pondModel: ${pondModel?.id ?? 'null'}
    - isAddingSchedule: $_isAddingSchedule
    - selectedTime: $selectedTime
    - dispensePerWeight: $dispensePerWeight
    - currentWeight: $currentWeight
    - errorMessage: '$_errorMessage'
    - description: '${descriptionController.text}'
    """);
  }

  @override
  void dispose() {
    Logger.debug("[PondFeedScheduleAddDataLogic] - dispose", "Disposing logic controller");
    descriptionController.dispose();
    Logger.debug("[PondFeedScheduleAddDataLogic] - dispose", "TextEditingController disposed");
    super.dispose();
  }
}