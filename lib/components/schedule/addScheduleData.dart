import 'package:digifloc_mobile_service/components/feed/feed.dart';
import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// ==================== UI CLASS (PROVIDER SETUP) ====================
class AddScheduleUI extends StatelessWidget {
  const AddScheduleUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) {
        // 1. Ambil FeedLogic untuk mendapatkan data dispense_weight
        final feedLogic = Provider.of<FeedLogic>(ctx, listen: false);
        final dispenseWeightFromApi =
            feedLogic.feedDetailData['dispense_weight'];

        // 2. Siapkan nilai default jika data dari API tidak valid
        double initialWeight = 0; // Nilai fallback/default
        if (dispenseWeightFromApi != null && dispenseWeightFromApi is num) {
          // Pastikan nilai tidak nol untuk menghindari pembagian dengan nol
          if (dispenseWeightFromApi > 0) {
            initialWeight = dispenseWeightFromApi.toDouble();
          }
        }

        // 3. Buat instance AddScheduleLogic dengan nilai yang sudah disiapkan
        return AddScheduleLogic(initialDispenseWeight: initialWeight);
      },
      child: const AddScheduleUIContent(),
    );
  }
}

/// ==================== UI CONTENT ====================
class AddScheduleUIContent extends StatelessWidget {
  const AddScheduleUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<AddScheduleLogic>(context);

    return SingleChildScrollView(
      child: Column(
        children: [
          // ==================== INPUT WAKTU (TIME PICKER) ====================
          _buildCard(
            title: "Waktu Jadwal",
            // subtitle: "Atur jam dan menit untuk jadwal pakan",
            child: ElevatedButton.icon(
              onPressed: () => logic.selectTime(context),
              icon: const Icon(
                Icons.access_time_filled_rounded,
                color: GlobalVar.backgroundColor,
              ),
              label: Text(
                logic.selectedTime == null
                    ? "Pilih Waktu"
                    // Gunakan context dari build method untuk format waktu
                    : logic.selectedTime!.format(context),
                style: const TextStyle(
                  fontSize: 16,
                  color: GlobalVar.backgroundColor,
                ),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: GlobalVar.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 5),

          // ==================== INPUT BERAT PAKAN (STEPPER) ====================
          _buildCard(
            title: "Berat Pakan",
            subtitle: "Kelipatan pakan per ${logic.dispensePerWeight} Kg",
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Tombol Kurang (-)
                IconButton.filled(
                  icon: const Icon(Icons.remove),
                  onPressed: () => logic.decrementWeight(),
                  style: IconButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
                  ),
                ),
                // Tampilan Berat
                Expanded(
                  child: Text(
                    '${logic.currentWeight.toStringAsFixed(1)} Kg',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Tombol Tambah (+)
                IconButton.filled(
                  icon: const Icon(Icons.add),
                  onPressed: () => logic.incrementWeight(),
                  style: IconButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // ==================== INPUT DESKRIPSI ====================
          _buildCard(
            title: "Deskripsi",
            // subtitle: "Opsional, tambahkan catatan untuk jadwal ini",
            child: TextField(
              controller: logic.descriptionController,
              decoration: const InputDecoration(
                labelText: "Deskripsi (Opsional)",
                labelStyle: TextStyle(
                  fontSize: 14,
                  color: Color.fromARGB(255, 145, 145, 145),
                ),

                // prefixIcon: Icon(Icons.description),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ==================== TOMBOL SIMPAN & BATAL ====================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 231, 246, 255),
                ),
                // Panggil fungsi onSave dari logic
                onPressed: logic.isAddingSchedule
                    ? null // Disable tombol saat proses berjalan
                    : () => logic.onSave(context),
                // icon: logic.isAddingSchedule
                //     ? const SizedBox(
                //         width: 20,
                //         height: 20,
                //         child: CircularProgressIndicator(
                //           strokeWidth: 2.5,
                //           color: Colors.white,
                //         ),
                //       )
                //     : const Icon(Icons.save),
                label: const Text(
                  "Simpan",
                  style: TextStyle(
                    fontSize: 16,
                    color: GlobalVar.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // ElevatedButton.icon(
              //   // Gunakan toggleScheduleForm dari PondDetailPageLogic untuk kembali
              //   onPressed: () => Provider.of<PondDetailPageLogic>(context, listen: false).toggleScheduleForm(),
              //   icon: const Icon(Icons.cancel),
              //   label: const Text("Batal"),
              //   style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              // ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // Helper widget untuk membuat Card
  Widget _buildCard({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Card(
      color: GlobalVar.backgroundColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey[600])),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// ==================== LOGIC CLASS ====================
class AddScheduleLogic extends ChangeNotifier {
  final TextEditingController descriptionController = TextEditingController();

  bool _isAddingSchedule = false;
  bool get isAddingSchedule => _isAddingSchedule;

  // State untuk UI
  TimeOfDay? selectedTime;
  final double dispensePerWeight;
  double currentWeight;

  AddScheduleLogic({required double initialDispenseWeight})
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
                surface: GlobalVar.backgroundColor,
                onSurface: GlobalVar.textPrimary,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: GlobalVar.secondaryColor,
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
      Provider.of<PondDetailPageLogic>(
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
      final errorCode = response?["error_code"];
      Logger.debug("addScheduleData", "payload: $response");
      Logger.debug("addScheduleData", "errorCode: $errorCode");

      String message;
      if (payload?["status"] != "success") {
        message = "Jadwal terlalu dekat dengan jadwal lain";
        if (errorCode == "409") {
          Logger.debug("addScheduleData", "errorCode 409: $errorCode");
          Provider.of<PondDetailPageLogic>(
            context,
            listen: false,
          ).HandleProcessResponse(errorCode, message);
          return false;
        }

        Logger.debug("addScheduleData", "errorCode 500: $errorCode");
        message = "Gagal menambahkan jadwal pakan";
        Provider.of<PondDetailPageLogic>(
          context,
          listen: false,
        ).HandleProcessResponse(errorCode, message);
        return false;
      }

      Provider.of<PondDetailPageLogic>(
        context,
        listen: false,
      ).HandleProcessResponse("000", "Berhasil menambahkan jadwal pakan");
      return true;
    } catch (e) {
      Logger.error("addScheduleData", "Exception: $e");
      Provider.of<PondDetailPageLogic>(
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
