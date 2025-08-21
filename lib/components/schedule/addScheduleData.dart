import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';

/// =======================
/// UI Page Tambah Jadwal Pakan
/// =======================
class AddScheduleUI extends StatefulWidget {
  const AddScheduleUI({Key? key}) : super(key: key);

  @override
  State<AddScheduleUI> createState() => _AddScheduleUIState();
}

class _AddScheduleUIState extends State<AddScheduleUI> {
  final TextEditingController hourController = TextEditingController();
  final TextEditingController minuteController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final AddScheduleLogic logic = AddScheduleLogic();

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    weightController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  /// Fungsi simpan jadwal
  Future<void> onSave() async {
    // Validasi jam
    if (!logic.validateHour(hourController.text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Jam harus antara 0-11")));
      return;
    }

    // Validasi menit
    if (!logic.validateMinute(minuteController.text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Menit harus antara 0-59")));
      return;
    }

    // Validasi berat
    if (!logic.validateWeight(weightController.text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Berat harus lebih dari 0")));
      return;
    }

    // Format jadwal jadi "HH:mm"
    final formattedSchedule = logic.formatSchedule(
      hourController.text,
      minuteController.text,
    );

    // Siapkan parameter request
    final data = {
      "unit_id": GlobalVar.currPondId,
      "schedule": formattedSchedule,
      "scheduled_feed_weight": double.tryParse(weightController.text) ?? 0,
      "description": descriptionController.text,
    };

    // Kirim data ke API
    final response = await logic.submitAddScheduleData(data);

    if (response['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Jadwal berhasil disimpan! ID baru: ${response['new_schedule_id']}",
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Tutup halaman setelah sukses
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal menyimpan jadwal: ${response['message']}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Input waktu (jam & menit)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: hourController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Jam (0-11)",
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: minuteController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Menit (0-59)",
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Input berat pakan
        TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Berat Pakan (Kg)",
            prefixIcon: Icon(Icons.scale),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Akan dibulatkan menjadi 1.0 Kg",
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 16),

        // Input deskripsi
        TextField(
          controller: descriptionController,
          decoration: const InputDecoration(
            labelText: "Deskripsi (Opsional)",
            prefixIcon: Icon(Icons.description),
          ),
        ),

        const Spacer(),

        // Tombol Simpan & Batal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(onPressed: onSave, child: const Text("Simpan")),
          ],
        ),
      ],
    );
  }
}

/// =======================
/// LOGIC UNTUK VALIDASI DAN REQUEST
/// =======================
class AddScheduleLogic {
  bool addingSchduleData = false;

  /// Validasi jam (0 - 11)
  bool validateHour(String value) {
    final h = int.tryParse(value) ?? -1;
    return h >= 0 && h <= 11;
  }

  /// Validasi menit (0 - 59)
  bool validateMinute(String value) {
    final m = int.tryParse(value) ?? -1;
    return m >= 0 && m <= 59;
  }

  /// Validasi berat (> 0)
  bool validateWeight(String value) {
    final w = double.tryParse(value) ?? -1;
    return w > 0;
  }

  /// Format schedule jadi "HH:mm"
  String formatSchedule(String hourStr, String mntStr) {
    Logger.debug("formatSchedule", " - hourStr $hourStr , mnStr: $mntStr");
    if (hourStr.isEmpty || mntStr.isEmpty) return "00:00";

    final hour = hourStr.padLeft(2, '0');
    final minute = mntStr.padLeft(2, '0');
    Logger.debug(
      "formatSchedule",
      " - hour formatted $hour , minute formatted: $minute",
    );
    return "$hour:$minute";
  }

  /// Submit data jadwal pakan ke server
  Future<Map<String, dynamic>> submitAddScheduleData(
    Map<String, dynamic> params,
  ) async {
    addingSchduleData = true;
    try {
      Logger.debug("SubmitAddScheduleData - params:", params);

      final response = await RequestHelper.mainProcess(
        processName: "add_schedule_data",
        params: params,
      );

      Logger.debug("SubmitAddScheduleData - response:", response);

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
      Logger.error("SubmitAddScheduleData Error:", err);
      return {"status": "failed", "message": "Gagal terhubung ke server"};
    } finally {
      addingSchduleData = false;
    }
  }
}
