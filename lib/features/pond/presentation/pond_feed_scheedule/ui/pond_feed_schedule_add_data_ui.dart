import 'package:digifloc_mobile_service/core/config/app_theme.dart';

import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/logic/pond_feed_schedule_add_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleAddDataUi extends StatelessWidget {
  const PondFeedScheduleAddDataUi({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) {},
      child: const FeedScheduleAddDataUiContent(),
    );
  }
}

class FeedScheduleAddDataUiContent extends StatelessWidget {
  const FeedScheduleAddDataUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<PondFeedScheduleAddLogic>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCard(
            title: "Waktu Jadwal",
            child: ElevatedButton.icon(
              onPressed: () => logic.selectTime(context),
              icon: const Icon(Icons.access_time_filled_rounded, color: AppTheme.backgroundColor),
              label: Text(
                logic.selectedTime == null
                    ? "Pilih Waktu"
                    : logic.selectedTime!.format(context),
                style: const TextStyle(fontSize: 16, color: AppTheme.backgroundColor),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          _buildCard(
            title: "Berat Pakan",
            subtitle: "Kelipatan pakan per ${logic.dispensePerWeight} Kg",
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  icon: const Icon(Icons.remove),
                  onPressed: logic.decrementWeight,
                  style: IconButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                ),
                Expanded(
                  child: Text(
                    '${logic.currentWeight.toStringAsFixed(1)} Kg',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton.filled(
                  icon: const Icon(Icons.add),
                  onPressed: logic.incrementWeight,
                  style: IconButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          _buildCard(
            title: "Deskripsi",
            child: TextField(
              controller: logic.descriptionController,
              decoration: const InputDecoration(
                labelText: "Deskripsi (Opsional)",
                labelStyle: TextStyle(fontSize: 14, color: Color.fromARGB(255, 145, 145, 145)),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: logic.isAddingSchedule ? null : () => logic.handleSave(context),
                icon: logic.isAddingSchedule
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Icon(Icons.save),
                label: const Text(
                  "Simpan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  minimumSize: const Size(140, 45),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => Provider.of<PondDetailLogic>(context, listen: false).toggleScheduleForm(),
                icon: const Icon(Icons.cancel),
                label: const Text("Batal"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  minimumSize: const Size(140, 45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, String? subtitle, required Widget child}) {
    return Card(
      color: AppTheme.backgroundColor,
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
