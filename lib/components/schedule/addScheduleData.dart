import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';

/// ==================== UI CLASS ====================
class AddScheduleUI extends StatefulWidget {
  const AddScheduleUI({Key? key}) : super(key: key);

  @override
  State<AddScheduleUI> createState() => _AddScheduleUIState();
}

class _AddScheduleUIState extends State<AddScheduleUI> {
  final AddScheduleLogic logic = AddScheduleLogic();

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Input waktu (jam & menit)
          _buildCard(
            title: "Waktu Jadwal",
            subtitle: "Atur jam dan menit untuk jadwal pakan",
            child: Row(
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
          ),

          const SizedBox(height: 16),

          // Input berat pakan
          _buildCard(
            title: "Berat Pakan",
            subtitle: "Masukkan jumlah pakan dalam kilogram",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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

          const SizedBox(height: 16),

          // Input deskripsi
          _buildCard(
            title: "Deskripsi",
            subtitle: "Opsional, tambahkan catatan untuk jadwal ini",
            child: TextField(
              controller: logic.descriptionController,
              decoration: const InputDecoration(
                labelText: "Deskripsi (Opsional)",
                prefixIcon: Icon(Icons.description),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Tombol Simpan & Batal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () => logic.onSave(context),
                icon: const Icon(Icons.save),
                label: const Text("Simpan"),
              ),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.cancel),
                label: const Text("Batal"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ==================== WIDGET CARD ====================
  Widget _buildCard({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey[600])),
            ],
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// ==================== LOGIC CLASS ====================
class AddScheduleLogic {
  final TextEditingController hourController = TextEditingController();
  final TextEditingController minuteController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  bool addingScheduleData = false;

  /// Dispose controller untuk menghindari memory leak
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    weightController.dispose();
    descriptionController.dispose();
  }

  /// ==================== VALIDASI INPUT ====================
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

  bool validateDescription(String value) {
    final d = value.trim();
    return d.length <= 12;
  }

  /// ==================== FORMAT DATA ====================
  dynamic parseScheduledFeedWeight(String value) {
    if (value.trim().isEmpty) return 0;

    final parsed = double.tryParse(value) ?? 0;

    // Kalau nilainya bulat → return int, kalau ada koma → return double
    if (parsed % 1 == 0) {
      return parsed.toInt();
    }
    return parsed;
  }

  String formatSchedule(String hourStr, String mntStr) {
    if (hourStr.isEmpty || mntStr.isEmpty) return "00:00";
    final hour = hourStr.padLeft(2, '0');
    final minute = mntStr.padLeft(2, '0');
    return "$hour:$minute";
  }

  /// ==================== SIMPAN JADWAL (PERSIAPAN PARAMS) ====================
  Future<void> onSave(BuildContext context) async {
    // Validasi jam
    if (!validateHour(hourController.text)) {
      _showSnack(context, "Jam harus antara 0-23", isError: true);
      return;
    }

    // Validasi menit
    if (!validateMinute(minuteController.text)) {
      _showSnack(context, "Menit harus antara 0-59", isError: true);
      return;
    }

    // Validasi berat
    if (!validateWeight(weightController.text)) {
      _showSnack(context, "Berat harus lebih dari 0", isError: true);
      return;
    }

    // Validasi deskripsi
    if (!validateDescription(descriptionController.text)) {
      _showSnack(context, "Deskripsi maksimal 12 karakter", isError: true);
      return;
    }

    // Format schedule dan weight
    final formattedSchedule = formatSchedule(
      hourController.text,
      minuteController.text,
    );
    final dynamic formattedWeight = parseScheduledFeedWeight(
      weightController.text,
    );

    // Buat params yang rapi
    final params = {
      "unit_id": GlobalVar.currPondId,
      "schedule": formattedSchedule,
      "scheduled_feed_weight": formattedWeight, // <<== DINAMIS
      "description": descriptionController.text,
    };

    // Kirim ke API
    final response = await addScheduleData(params);

    if (response['status'] == 'success') {
      _showSnack(
        context,
        "Jadwal berhasil disimpan! ID baru: ${response['new_schedule_id']}",
        isError: false,
      );
      Navigator.pop(context);
    } else {
      _showSnack(
        context,
        "Gagal menyimpan jadwal: ${response['message']}",
        isError: true,
      );
    }
  }

  /// ==================== KIRIM DATA KE API ====================
  Future<Map<String, dynamic>> addScheduleData(
    Map<String, dynamic> params,
  ) async {
    addingScheduleData = true;
    try {
      Logger.debug("AddScheduleData - params:", params);

      final response = await RequestHelper.mainProcess(
        processName: "add_schedule_data",
        params: params,
      );

      Logger.debug("AddScheduleData - response:", response);

      if (response['payload'] != null &&
          response['payload']['status'] == "success") {
        return {
          "status": "success",
          "new_schedule_id": response['payload']['new_schedule_id'],
        };
      } else {
        return {
          "status": "failed",
          "message":
              response['payload']?['message'] ?? "Terjadi kesalahan server",
        };
      }
    } catch (err) {
      Logger.error("AddScheduleData Error:", err);
      return {"status": "failed", "message": "Gagal terhubung ke server"};
    } finally {
      addingScheduleData = false;
    }
  }

  /// ==================== SNACKBAR UNTUK NOTIFIKASI ====================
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
}
