import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/model/pond_detail_model.dart';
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

  final FeedScheduleRepository _repository;

  FeedScheduleAddLogic({required double initialDispenseWeight})
    : dispensePerWeight = initialDispenseWeight,
      currentWeight = initialDispenseWeight,
      _repository = FeedScheduleRepository(ApiMainService());

  // Method untuk menampilkan Time Picker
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

  /// ==================== VALIDATION & FORMATTING ====================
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

  /// ==================== ON SAVE ====================
  Future<void> onSave(BuildContext context) async {
    if (selectedTime == null) {
      _showSnack(context, "Waktu jadwal harus dipilih", isError: true);
      return;
    }
    if (!validateDescription(descriptionController.text)) {
      _showSnack(context, "Deskripsi maksimal 50 karakter", isError: true);
      return;
    }

    final pondDetail =
        Provider.of<PondDetailLogic>(
              context,
              listen: false,
            ).pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      _showSnack(context, "Kolam tidak valid", isError: true);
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
      Provider.of<PondDetailLogic>(
        context,
        listen: false,
      ).toggleScheduleForm();
    }
  }

  /* ----------- ADD SCHEDULE DATA (API CALL) ------------ */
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

      Logger.debug(
        "addScheduleData",
        "Params: {"
            "unit_id: $unitId, "
            "schedule: $schedule, "
            "scheduled_feed_weight: $scheduledFeedWeight, "
            "description: $description"
            "}",
      );
      Logger.debug("addScheduleData", "Response: $response");

      final payload = response['payload'];
      final errorCode = response["error_code"];

      if (payload?["status"] != "success") {
        String message = "Gagal menambahkan jadwal pakan";
        if (errorCode == "409") {
          message = "Jadwal terlalu dekat dengan jadwal lain";
        }

        Provider.of<PondDetailLogic>(
          context,
          listen: false,
        ).HandleProcessResponse(errorCode, message);
        return false;
      }

      Provider.of<PondDetailLogic>(
        context,
        listen: false,
      ).HandleProcessResponse("000", "Berhasil menambahkan jadwal pakan");
      return true;
    } catch (e) {
      Logger.error("addScheduleData", "Exception: $e");
      Provider.of<PondDetailLogic>(
        context,
        listen: false,
      ).HandleProcessResponse("500", "Terjadi kesalahan pada sistem");
      return false;
    } finally {
      _isAddingSchedule = false;
      notifyListeners();
    }
  }

  void _showSnack(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }
}
