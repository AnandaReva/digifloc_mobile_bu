import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/logic/pond_detail_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// ==================== LOGIC CLASS ====================
class FeedScheduleAddLogic extends ChangeNotifier {
  final TextEditingController descriptionController = TextEditingController();

  bool _isAddingSchedule = false;
  bool get isAddingSchedule => _isAddingSchedule;

  // State untuk UI
  TimeOfDay? selectedTime;
  final double dispensePerWeight;
  double currentWeight;

  FeedScheduleAddLogic({required double initialDispenseWeight})
      : dispensePerWeight = initialDispenseWeight,
        currentWeight = initialDispenseWeight;

  // ==================== POPUP HELPER ====================
  void ShowPopup(
    BuildContext context, {
    required String status,
    required String title,
    required String message,
  }) {
    context.read<PopupInfoLogic>().show(
          status: status,
          title: title,
          message: message,
        );
  }

  // ==================== TIME PICKER ====================
  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: ThemeData.light().copyWith(
              primaryColor: const Color.fromARGB(255, 99, 194, 245),
              colorScheme: const ColorScheme.light(
                primary: Color.fromARGB(255, 99, 194, 245),
                onPrimary: Colors.white,
                surface: AppTheme.backgroundColor,
                onSurface: AppTheme.textPrimary,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.secondaryColor,
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null && picked != selectedTime) {
      selectedTime = picked;
      notifyListeners();
    }
  }

  // ==================== WEIGHT CONTROL ====================
  void incrementWeight() {
    currentWeight += dispensePerWeight;
    notifyListeners();
  }

  void decrementWeight() {
    if (currentWeight > dispensePerWeight) {
      currentWeight -= dispensePerWeight;
      notifyListeners();
    }
  }

  // ==================== VALIDATION & FORMATTING ====================
  bool validateDescription(String value) {
    return value.trim().length <= 50;
  }

  dynamic parseScheduledFeedWeight(double value) {
    return (value % 1 == 0) ? value.toInt() : value;
  }

  String formatSchedule(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  // ==================== ON SAVE ====================
  Future<void> onSave(BuildContext context) async {
    if (selectedTime == null) {
      ShowPopup(
        context,
        status: "error",
        title: "Validasi",
        message: "Waktu jadwal harus dipilih",
      );
      return;
    }
    if (!validateDescription(descriptionController.text)) {
      ShowPopup(
        context,
        status: "error",
        title: "Validasi",
        message: "Deskripsi maksimal 50 karakter",
      );
      return;
    }

    final pondDetail =
        Provider.of<PondDetailLogic>(context, listen: false).pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      ShowPopup(
        context,
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak valid",
      );
      return;
    }

    // Format data
    final formattedSchedule = formatSchedule(selectedTime!);
    final dynamic formattedWeight = parseScheduledFeedWeight(currentWeight);

    final success = await _addScheduleData(
      context,
      unitId: pondDetail.id,
      schedule: formattedSchedule,
      scheduledFeedWeight: formattedWeight,
      description: descriptionController.text,
    );

    if (success) {
      // Tutup form setelah berhasil
      Provider.of<PondDetailLogic>(context, listen: false).toggleScheduleForm();
    }
  }

  // ==================== API CALL ====================
  Future<bool> _addScheduleData(
    BuildContext context, {
    required int unitId,
    required String schedule,
    required dynamic scheduledFeedWeight,
    required String description,
  }) async {
    _isAddingSchedule = true;
    notifyListeners();

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);

      final response = await repo.addScheduleData(
        unitId: unitId,
        schedule: schedule,
        scheduledFeedWeight: scheduledFeedWeight,
        description: description,
      );

      Logger.debug("addScheduleData", "Params: {"
          "unit_id: $unitId, "
          "schedule: $schedule, "
          "scheduled_feed_weight: $scheduledFeedWeight, "
          "description: $description"
          "}");
      Logger.debug("addScheduleData", "Response: $response");

      final payload = response['payload'];
      final errorCode = response["error_code"];

      if (payload?["status"] != "success") {
        String message = "Gagal menambahkan jadwal pakan";
        if (errorCode == "409") {
          message = "Jadwal terlalu dekat dengan jadwal lain";
        }
        ShowPopup(
          context,
          status: "error",
          title: "Gagal",
          message: message,
        );
        return false;
      }

      ShowPopup(
        context,
        status: "success",
        title: "Berhasil",
        message: "Jadwal pakan berhasil ditambahkan",
      );
      return true;
    } catch (e) {
      Logger.error("addScheduleData", "Exception: $e");
      ShowPopup(
        context,
        status: "error",
        title: "Kesalahan",
        message: "Terjadi kesalahan pada sistem",
      );
      return false;
    } finally {
      _isAddingSchedule = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }
}
