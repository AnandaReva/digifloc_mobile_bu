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
    return Consumer<PondFeedLogic>(
      builder: (context, logic, child) {
        if (!logic.isInitialized) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            logic.init();
          });
          return const Center(child: CircularProgressIndicator());
        }

        if (logic.currPondData == null) {
          return const Center(child: Text('Data feed belum tersedia'));
        }

        final isWarning = logic.currentFeedWeight! < 10;

        return Card(
          color: AppTheme.backgroundColor,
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
                      '${logic.currentFeedWeight} kg',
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
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.backgroundColor,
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
