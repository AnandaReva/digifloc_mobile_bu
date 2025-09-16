import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/logic/pond_feed_schedule_list_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleAddLogic extends ChangeNotifier {
  final TextEditingController descriptionController = TextEditingController();

  PondFeedModel? feedModel;

  bool _isAddingSchedule = false;
  bool get isAddingSchedule => _isAddingSchedule;

  TimeOfDay? selectedTime;

  late double dispensePerWeight;
  late double currentWeight;

  /// Variabel baru untuk menampung data schedule baru sebelum submit
  Map<String, dynamic> newScheduleData = {
    "schedule": "",
    "scheduledFeedWeight": 0,
    "description": "",
  };

  /// Inisialisasi dari feedModel
  void init() {
    if (feedModel == null) {
      throw Exception("[FeedScheduleAddLogic] - feedModel not initialized");
    }

    dispensePerWeight = feedModel!.dispenseWeight;
    currentWeight = feedModel!.currentWeight > 0
        ? feedModel!.currentWeight
        : dispensePerWeight;

    notifyListeners();
  }

  /// =================== SELECT TIME ===================
  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (picked != null && picked != selectedTime) {
      selectedTime = picked;
      Logger.debug(
        "[FeedScheduleAddLogic] - selectTime",
        "Selected time updated: $selectedTime",
      );
      notifyListeners();
    }
  }

  /// =================== INCREMENT & DECREMENT WEIGHT ===================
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

  /// ================= HANDLE SAVE DENGAN KONFIRMASI =================
  Future<void> handleSave(BuildContext context) async {
    final pondDetailLogic = Provider.of<PondDetailLogic>(context, listen: false);
    final feedScheduleListLogic =
        Provider.of<PondFeedScheduleListLogic>(context, listen: false);

    // Validasi form
    if (selectedTime == null) {
      pondDetailLogic.ShowPopupInfo(
        status: "error",
        title: "Validasi",
        message: "Waktu jadwal harus dipilih",
      );
      return;
    }

    if (!validateDescription(descriptionController.text)) {
      pondDetailLogic.ShowPopupInfo(
        status: "error",
        title: "Validasi",
        message: "Deskripsi maksimal 50 karakter",
      );
      return;
    }

    final pondDetail = pondDetailLogic.pondDetailData;
    if (pondDetail == null || pondDetail.id <= 0) {
      pondDetailLogic.ShowPopupInfo(
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak valid",
      );
      return;
    }

    // Simpan ke newScheduleData
    newScheduleData["schedule"] = formatSchedule(selectedTime!);
    newScheduleData["scheduledFeedWeight"] = parseScheduledFeedWeight(currentWeight);
    newScheduleData["description"] = descriptionController.text.trim();

    // Tampilkan popup konfirmasi sebelum submit
    bool confirmed = await pondDetailLogic.ShowPopupConfirm(
      title: "Konfirmasi Tambah",
      message:
          "Apakah kamu yakin ingin menambahkan jadwal pakan ini?\n\n"
          "Waktu: ${newScheduleData['schedule']}\n"
          "Berat Pakan: ${newScheduleData['scheduledFeedWeight']} kg\n"
          "Deskripsi: ${newScheduleData['description']}",
    );

    if (!confirmed) return;

    // Submit ke API
    final success = await _addScheduleData(
      context,
      unitId: pondDetail.id,
      schedule: newScheduleData["schedule"],
      scheduledFeedWeight: newScheduleData["scheduledFeedWeight"],
      description: newScheduleData["description"],
    );

    if (success) {
      pondDetailLogic.toggleScheduleForm();
      await feedScheduleListLogic.SearchSchedules();
    }
  }

  /// =================== HELPER ===================
  bool validateDescription(String value) => value.trim().length <= 50;

  dynamic parseScheduledFeedWeight(double value) =>
      (value % 1 == 0) ? value.toInt() : value;

  String formatSchedule(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  /// =================== API ===================
  Future<bool> _addScheduleData(
    BuildContext context, {
    required int unitId,
    required String schedule,
    required dynamic scheduledFeedWeight,
    required String description,
  }) async {
    _isAddingSchedule = true;
    notifyListeners();

    final pondDetailLogic = Provider.of<PondDetailLogic>(context, listen: false);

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
        String message = "Gagal menambahkan jadwal pakan";
        if (errorCode == "409") message = "Jadwal terlalu dekat dengan jadwal lain";

        pondDetailLogic.ShowPopupInfo(
          status: "error",
          title: "Gagal",
          message: message,
        );
        return false;
      }

      pondDetailLogic.ShowPopupInfo(
        status: "success",
        title: "Berhasil",
        message: "Jadwal pakan berhasil ditambahkan",
      );
      return true;
    } catch (e) {
      pondDetailLogic.ShowPopupInfo(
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
}
