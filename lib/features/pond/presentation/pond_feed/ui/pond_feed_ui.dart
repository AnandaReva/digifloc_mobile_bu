import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed/logic/pond_feed_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondFeedUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    // Provider PondFeedLogic sudah dibuat di parent PondDetailUi
    return const PondFeedUiContent();
  }
}

class PondFeedUiContent extends StatelessWidget {
  const PondFeedUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondFeedLogic>(context, listen: true);

    if (!logic.isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        logic.init();
      });
      return const Center(child: CircularProgressIndicator());
    }

    if (logic.currentFeedWeight == null) {
      return const Center(child: Text('Data feed belum tersedia'));
    }

    final isWarning = logic.currentFeedWeight! < 10;
    final isCritical = logic.currentFeedWeight! < 5;

    return Card(
      color: AppTheme.backgroundColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'DigiFeed',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),

            // Feed Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  Icons.set_meal,
                  color: isCritical
                      ? Colors.red
                      : isWarning
                          ? Colors.orange
                          : Colors.green,
                  size: 50,
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimasi Sisa Pakan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Kapasitas Total',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${logic.currentFeedWeight?.toStringAsFixed(1)} kg',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isCritical
                            ? Colors.red
                            : isWarning
                                ? Colors.orange
                                : Colors.green,
                      ),
                    ),
                    Text(
                      '${logic.feedCapacity?.toStringAsFixed(1)} kg',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Progress Bar
            LinearProgressIndicator(
              value: logic.feedCapacity != null && logic.feedCapacity! > 0
                  ? (logic.currentFeedWeight! / logic.feedCapacity!)
                  : 0,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                isCritical
                    ? Colors.red
                    : isWarning
                        ? Colors.orange
                        : Colors.green,
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 15),

            // Dispense Button
            ElevatedButton(
              onPressed: logic.isLoading
                  ? null
                  : () async {
                      Logger.debug(
                        "PondFeedUi",
                        "'Berikan Pakan Sekarang' clicked.",
                      );

                      // 🔹 Contoh pemanggilan popup confirm
                      final confirmed = await logic.onShowConfirmPopup(
                        "Konfirmasi",
                        "Apakah Anda yakin ingin memberikan pakan sekarang?",
                      );

                      if (confirmed) {
                        logic.dispenseFeed();

                        // Bisa juga panggil popup info setelah dispense
                        logic.onShowPopupInfo(
                          "success",
                          "Berhasil",
                          "Pakan berhasil diberikan",
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    logic.isLoading ? Colors.grey : AppTheme.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: logic.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text('Berikan Pakan Sekarang'),
            ),

            // Refresh Button
            TextButton(
              onPressed: logic.isLoading ? null : logic.refreshFeedData,
              child: const Text(
                'Refresh Data',
                style: TextStyle(color: AppTheme.primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
