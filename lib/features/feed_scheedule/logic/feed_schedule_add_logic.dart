import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/ui/pond_detail_ui.dart';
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

  // Method untuk menampilkan Time Picker
  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          // Paksa TimePicker menggunakan format 24 jam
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
    // Validasi
    if (selectedTime == null) {
      _showSnack(context, "Waktu jadwal harus dipilih", isError: true);
      return;
    }
    if (!validateDescription(descriptionController.text)) {
      _showSnack(context, "Deskripsi maksimal 50 karakter", isError: true);
      return;
    }

    // Format data
    final formattedSchedule = formatSchedule(selectedTime!);
    final dynamic formattedWeight = parseScheduledFeedWeight(currentWeight);
    final params = {
      "unit_id": GlobalVar.currPondId,
      "schedule": formattedSchedule,
      "scheduled_feed_weight": formattedWeight,
      "description": descriptionController.text,
    };

    // Kirim ke API
    final success = await _addScheduleData(context, params); // Teruskan context
    if (success) {
      // Kembali ke daftar jadwal
      Provider.of<PondDetailUiLogic>(
        context,
        listen: false,
      ).toggleScheduleForm();
    }
  }

  /* ----------- ADD SCHEDULE DATA (API CALL) ------------ */
  Future<bool> _addScheduleData(
    BuildContext context,
    Map<String, dynamic> formattedParams,
  ) async {
    _isAddingSchedule = true;
    notifyListeners();

    try {
      final response = await RequestHelper.mainProcess(
        processName: "add_schedule_data",
        params: formattedParams,
      );

      Logger.debug("addScheduleData", "Sending params: $formattedParams");
      Logger.debug("addScheduleData", "Response: $response");

      final payload = response['payload'];
      final errorCode = response["error_code"];
      Logger.debug("addScheduleData", "payload: $response");
      Logger.debug("addScheduleData", "errorCode: $errorCode");

      String message;
      if (payload?["status"] != "success") {
        message = "Jadwal terlalu dekat dengan jadwal lain";
        if (errorCode == "409") {
          Logger.debug("addScheduleData", "errorCode 409: $errorCode");
          Provider.of<PondDetailUiLogic>(
            context,
            listen: false,
          ).HandleProcessResponse(errorCode, message);
          return false;
        }

        Logger.debug("addScheduleData", "errorCode 500: $errorCode");
        message = "Gagal menambahkan jadwal pakan";
        Provider.of<PondDetailUiLogic>(
          context,
          listen: false,
        ).HandleProcessResponse(errorCode, message);
        return false;
      }

      Provider.of<PondDetailUiLogic>(
        context,
        listen: false,
      ).HandleProcessResponse("000", "Berhasil menambahkan jadwal pakan");
      return true;
    } catch (e) {
      Logger.error("addScheduleData", "Exception: $e");
      Provider.of<PondDetailUiLogic>(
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
