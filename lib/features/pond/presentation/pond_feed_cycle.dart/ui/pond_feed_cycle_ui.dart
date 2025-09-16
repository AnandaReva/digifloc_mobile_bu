import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_cycle.dart/logic/pond_feed_cycle_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedCycleUi extends StatelessWidget {
  const PondFeedCycleUi({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PondFeedCycleLogic>(
      create: (context) {
        final logic = PondFeedCycleLogic();
        logic.fetchCycleData();
        return logic;
      },
      child: const FeedCycleUiContent(),
    );
  }
}

class FeedCycleUiContent extends StatelessWidget {
  const FeedCycleUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondFeedCycleLogic>(context, listen: true);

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
  }
}
