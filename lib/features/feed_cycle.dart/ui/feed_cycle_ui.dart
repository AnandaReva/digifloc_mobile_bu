import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/feed_cycle.dart/logic/feed_cycle_logic.dart';
import 'package:flutter/material.dart';


class FeedCycleUi extends StatefulWidget {
  const FeedCycleUi({super.key});

  @override
  State<FeedCycleUi> createState() => _CycleUIState();
}

class _CycleUIState extends State<FeedCycleUi> {
  late final FeedCycleLogic logic;

  @override
  void initState() {
    super.initState();
    logic = FeedCycleLogic();
    logic.fetchCycleData();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logic,
      builder: (context, _) {
        if (logic.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        return Card(
          color: AppTheme.backgroundColor,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Siklus Budidaya',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),

                if (!logic.isCycleStarted) ...[
                  Text(
                    'Siklus budidaya belum dimulai',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: logic.startCycle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: AppTheme.backgroundColor,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text('Mulai Siklus'),
                  ),
                ] else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// Info tanggal mulai
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hari ${logic.currentDay}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            logic.startDateFormatted,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),

                      const Icon(
                        Icons.arrow_forward_rounded, 
                        color: AppTheme.primaryColor,
                        size: 36,
                      ),

                      /// Info tanggal selesai
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Hari ${logic.totalDay}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            logic.endDateFormatted,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: logic.stopCycle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: AppTheme.backgroundColor,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text('Hentikan Siklus'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
