
import 'package:digifloc_mobile_service/features/feed/logic/feed_logic.dart';
import 'package:digifloc_mobile_service/globalVar.dart';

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
