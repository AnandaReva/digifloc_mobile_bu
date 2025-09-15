
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/feed/logic/feed_logic.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

class FeedUi extends StatelessWidget {
  const FeedUi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FeedLogic>(
      builder: (context, logic, child) {
        // Loading state
        if (!logic.isInitialized || logic.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Kalau data feed belum tersedia
        if (logic.feedDetail == null) {
          return const Center(child: Text('Data feed belum tersedia'));
        }

        // Ambil model
        final feed = logic.feedDetail!;
        final isWarning = feed.currentWeight < 10; // threshold, bisa diubah

        return Card(
          color: GlobalVar.backgroundColor,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.set_meal,
                      color: isWarning ? Colors.red : Colors.blue,
                      size: 50,
                    ),
                    const Text(
                      'Estimasi Sisa Pakan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${feed.currentWeight} kg',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ElevatedButton(
                  onPressed: () {
                    Logger.debug("'Berikan Pakan Sekarang' clicked.");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
                    foregroundColor: GlobalVar.backgroundColor,
                    minimumSize: const Size(double.infinity, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Berikan Pakan Sekarang'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
