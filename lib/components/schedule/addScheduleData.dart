import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// ==================== UI CLASS ====================
class AddScheduleUI extends StatelessWidget {
  const AddScheduleUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) {
        final logic = AddScheduleLogic();
        Future.microtask(() => logic.init(ctx));
        return logic;
      },
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: AddScheduleUIContent(),
      ),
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
          // ==================== INPUT WAKTU ====================
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Waktu Jadwal",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Atur jam dan menit untuk jadwal pakan",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: logic.hourController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Jam (0-23)",
                            prefixIcon: Icon(Icons.access_time),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: logic.minuteController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Menit (0-59)",
                            prefixIcon: Icon(Icons.access_time),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ==================== INPUT BERAT PAKAN ====================
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Berat Pakan",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Masukkan jumlah pakan dalam kilogram",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: logic.weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Berat Pakan (Kg)",
                      prefixIcon: Icon(Icons.scale),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Jika diisi 1.0 maka otomatis menjadi 1",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ==================== INPUT DESKRIPSI ====================
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Deskripsi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Opsional, tambahkan catatan untuk jadwal ini",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: logic.descriptionController,
                    decoration: const InputDecoration(
                      labelText: "Deskripsi (Opsional)",
                      prefixIcon: Icon(Icons.description),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ==================== TOMBOL SIMPAN JADWAL ====================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: logic.isAddingSchedule
                    ? const Text("Menyimpan...")
                    : const Text("Simpan Jadwal"),
                onPressed: logic.isAddingSchedule
                    ? null
                    : () async {
                        // Tampilkan konfirmasi sebelum simpan
                        Provider.of<PondDetailPageLogic>(
                          context,
                          listen: false,
                        ).HandleConfirmation(
                          title: "Konfirmasi Jadwal",
                          message:
                              "Apakah kamu yakin ingin menambahkan jadwal pakan ini?",
                          status: "warning",
                          onConfirm: () async {
                            Logger.info(
                              "HandleConfirmation",
                              "User confirmed adding schedule data",
                            );

                            final formattedSchedule = logic.formatSchedule(
                              logic.hourController.text,
                              logic.minuteController.text,
                            );

                            final dynamic formattedWeight = logic
                                .parseScheduledFeedWeight(
                                  logic.weightController.text,
                                );

                            final params = {
                              "unit_id": GlobalVar.currPondId,
                              "schedule": formattedSchedule,
                              "scheduled_feed_weight": formattedWeight,
                              "description": logic.descriptionController.text,
                            };

                            await logic.addScheduleData(params);
                            Logger.info(
                              "AddScheduleUI",
                              "Successfully adding schedule data",
                            );
                          },
                          onCancel: () {
                            Logger.info(
                              "HandleConfirmation",
                              "User cancelled operation",
                            );
                          },
                        );
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ==================== LOGIC CLASS ====================
class AddScheduleLogic extends ChangeNotifier {
  final TextEditingController hourController = TextEditingController();
  final TextEditingController minuteController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  late BuildContext _context;
  bool _isAddingSchedule = false;
  bool get isAddingSchedule => _isAddingSchedule;

  void init(BuildContext context) {
    _context = context;
  }

  /// ==================== VALIDATION ====================
  bool validateHour(String value) {
    final h = int.tryParse(value) ?? -1;
    return h >= 0 && h <= 23;
  }

  bool validateMinute(String value) {
    final m = int.tryParse(value) ?? -1;
    return m >= 0 && m <= 59;
  }

  bool validateWeight(String value) {
    final w = double.tryParse(value) ?? -1;
    return w > 0;
  }

  dynamic parseScheduledFeedWeight(String value) {
    if (value.trim().isEmpty) return 0;
    final parsed = double.tryParse(value) ?? 0;
    return (parsed % 1 == 0) ? parsed.toInt() : parsed;
  }

  String formatSchedule(String hourStr, String mntStr) {
    if (hourStr.isEmpty || mntStr.isEmpty) return "00:00";
    final hour = hourStr.padLeft(2, '0');
    final minute = mntStr.padLeft(2, '0');
    return "$hour:$minute";
  }

  /* ----------- ADD SCHEDULE DATA ------------ */

  Future<bool> addScheduleData(Map<String, dynamic> formattedParams) async {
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

      if (payload?["status"] != "success") {
        Provider.of<PondDetailPageLogic>(
          _context,
          listen: false,
        ).HandleProcessResponse("500", "Gagal menambahkan jadwal pakan");
        return false;
      }

      Provider.of<PondDetailPageLogic>(
        _context,
        listen: false,
      ).HandleProcessResponse("000", "Berhasil menambahkan jadwal pakan");
      return true;
    } catch (e) {
      Logger.error("addScheduleData", "Exception: $e");

      Provider.of<PondDetailPageLogic>(
        _context,
        listen: false,
      ).HandleProcessResponse("500", "Terjadi kesalahan pada sistem");
      return false;
    } finally {
      _isAddingSchedule = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    weightController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
