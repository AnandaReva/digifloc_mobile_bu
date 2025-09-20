import 'dart:async';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/logic/pond_feed_schedule_add_data_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleAddDataUi extends StatelessWidget {
  final Function() onNavigateBack;
  final Function() onRefreshSchedules;

  const PondFeedScheduleAddDataUi({
    super.key,
    required this.onNavigateBack,
    required this.onRefreshSchedules,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => PondFeedScheduleAddDataLogic(
        onNavigateBack: onNavigateBack,
        onRefreshSchedules: onRefreshSchedules,

        // ✅ gunakan provider dari root MyApp
        onShowPopupInfo: (String status, String title, String message) {
          context.read<PopupInfoLogic>().show(
                status: status,
                title: title,
                message: message,
              );
        },
        onShowConfirmPopup: (String title, String message,
            {String confirmText = "Ya", String cancelText = "Tidak"}) {
          final completer = Completer<bool>();
          context.read<PopupConfirmLogic>().show(
                title: title,
                message: message,
                confirmText: confirmText,
                onConfirm: () => completer.complete(true),
                onCancel: () => completer.complete(false),
              );
          return completer.future;
        },
      ),
      child: const FeedScheduleAddDataUiContent(),
    );
  }
}


class FeedScheduleAddDataUiContent extends StatelessWidget {


  const FeedScheduleAddDataUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<PondFeedScheduleAddDataLogic>();

    // Initialize logic dengan pondModel
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (logic.pondModel == null) {
        logic.init();
      }
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCard(
            title: "Waktu Jadwal",
            child: ElevatedButton.icon(
              onPressed: () => _showTimePicker(context, logic),
              icon: const Icon(
                Icons.access_time_filled_rounded,
                color: AppTheme.backgroundColor,
              ),
              label: Text(
                logic.selectedTime == null
                    ? "Pilih Waktu"
                    : _formatTimeOfDay(logic.selectedTime!),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.backgroundColor,
                ),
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
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                  ),
                ),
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
                IconButton.filled(
                  icon: const Icon(Icons.add),
                  onPressed: logic.incrementWeight,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          _buildCard(
            title: "Deskripsi",
            child: TextField(
              controller: logic.descriptionController,
              onChanged: logic.updateDescription,
              decoration: const InputDecoration(
                labelText: "Deskripsi (Opsional)",
                labelStyle: TextStyle(
                  fontSize: 14,
                  color: Color.fromARGB(255, 145, 145, 145),
                ),
                border: OutlineInputBorder(),
              ),
              maxLength: 50,
            ),
          ),
          const SizedBox(height: 16),

          if (logic.errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                logic.errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: logic.isAddingSchedule
                    ? null
                    : () => logic.handleSave(),
                icon: logic.isAddingSchedule
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: const Text(
                  "Simpan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  minimumSize: const Size(140, 45),
                  disabledBackgroundColor: Colors.grey,
                ),
              ),
              ElevatedButton.icon(
                onPressed: logic.isAddingSchedule ? null : logic.onNavigateBack,
                icon: const Icon(Icons.cancel),
                label: const Text("Batal"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  minimumSize: const Size(140, 45),
                  disabledBackgroundColor: Colors.grey[300],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Card(
      color: AppTheme.backgroundColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Future<void> _showTimePicker(
    BuildContext context,
    PondFeedScheduleAddDataLogic logic,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: logic.selectedTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      logic.updateSelectedTime(picked);
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
