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
  // Logic diinisialisasi di sini
  final AddScheduleLogic logic = AddScheduleLogic();

  // State untuk menyimpan input dari UI
  TimeOfDay? _selectedTime;
  late double _currentWeight;

  @override
  void initState() {
    super.initState();
    // Inisialisasi berat pakan awal berdasarkan kelipatan
    _currentWeight = logic.dispensePerWeight;
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  // Fungsi untuk menampilkan Time Picker
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Input waktu (jam & menit) menggunakan Time Picker
          _buildCard(
            title: "Waktu Jadwal",
            subtitle: "Atur jam dan menit untuk jadwal pakan",
            child: OutlinedButton.icon(
              onPressed: () => _selectTime(context),
              icon: const Icon(Icons.access_time_filled_rounded),
              label: Text(
                _selectedTime == null
                    ? "Pilih Waktu"
                    : _selectedTime!.format(context),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Input berat pakan menggunakan Stepper Control
          _buildCard(
            title: "Berat Pakan",
            subtitle: "Kelipatan pakan per ${logic.dispensePerWeight} Kg",
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Tombol Kurang (-)
                IconButton.filled(
                  icon: const Icon(Icons.remove),
                  onPressed: () {
                    setState(() {
                      // Pastikan berat tidak kurang dari kelipatan minimum
                      if (_currentWeight > logic.dispensePerWeight) {
                        _currentWeight -= logic.dispensePerWeight;
                      }
                    });
                  },
                  style: IconButton.styleFrom(backgroundColor: Colors.red.shade300),
                ),
                // Tampilan Berat
                Expanded(
                  child: Text(
                    // Format angka agar rapi (maksimal 1 angka di belakang koma)
                    '${_currentWeight.toStringAsFixed(1)} Kg',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                // Tombol Tambah (+)
                IconButton.filled(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    setState(() {
                      _currentWeight += logic.dispensePerWeight;
                    });
                  },
                  style: IconButton.styleFrom(backgroundColor: Colors.green.shade400),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Input deskripsi (Tidak berubah)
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
                // Kirim state dari UI ke logic saat tombol ditekan
                onPressed: () => logic.onSave(context, _selectedTime, _currentWeight),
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
  // Controller yang masih dibutuhkan hanya untuk deskripsi
  final TextEditingController descriptionController = TextEditingController();

  // Variabel untuk kelipatan berat pakan
  final double dispensePerWeight = 0.2; // Contoh: kelipatan 0.2 Kg

  bool addingScheduleData = false;

  /// Dispose controller untuk menghindari memory leak
  void dispose() {
    descriptionController.dispose();
  }

  /// ==================== VALIDASI INPUT ====================
  // Validasi deskripsi tetap sama
  bool validateDescription(String value) {
    final d = value.trim();
    return d.length <= 12;
  }

  /// ==================== FORMAT DATA ====================
  dynamic parseScheduledFeedWeight(double value) {
    // Kalau nilainya bulat → return int, kalau ada koma → return double
    if (value % 1 == 0) {
      return value.toInt();
    }
    return value;
  }

  String formatSchedule(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  /// ==================== SIMPAN JADWAL (PERSIAPAN PARAMS) ====================
  Future<void> onSave(BuildContext context, TimeOfDay? selectedTime, double currentWeight) async {
    // Validasi waktu
    if (selectedTime == null) {
      _showSnack(context, "Waktu jadwal harus dipilih", isError: true);
      return;
    }

    // Validasi berat (sebenarnya sudah terkontrol oleh UI, tapi baik untuk ada)
    if (currentWeight <= 0) {
      _showSnack(context, "Berat harus lebih dari 0", isError: true);
      return;
    }

    // Validasi deskripsi
    if (!validateDescription(descriptionController.text)) {
      _showSnack(context, "Deskripsi maksimal 12 karakter", isError: true);
      return;
    }

    // Format schedule dan weight
    final formattedSchedule = formatSchedule(selectedTime);
    final dynamic formattedWeight = parseScheduledFeedWeight(currentWeight);

    // Buat params yang rapi
    final params = {
      "unit_id": GlobalVar.currPondId,
      "schedule": formattedSchedule,
      "scheduled_feed_weight": formattedWeight,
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
      // Logger dipertahankan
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
