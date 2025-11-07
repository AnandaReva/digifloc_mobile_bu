import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_cycle.dart/logic/pond_feed_cycle_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedCycleUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondFeedCycleUi({
    super.key,
    required this.currPondData,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondFeedCycleLogic(),
      child: Consumer<PondFeedCycleLogic>(
        builder: (context, logic, _) {
          // Jalankan init setelah build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!logic.isInitialized) {
              final pondId = currPondData["id"] as int;
              logic.init(context, pondId);
            }
          });

          return const FeedCycleUiContent();
        },
      ),
    );
  }
}

class FeedCycleUiContent extends StatelessWidget {
  const FeedCycleUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondFeedCycleLogic>(context, listen: true);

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
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            if (logic.isLoading) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ] else if (!logic.isCycleStarted) ...[
              _buildNotStartedState(logic),
            ] else ...[
              _buildActiveCycleState(logic),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotStartedState(PondFeedCycleLogic logic) {
    return Column(
      children: [
        Text(
          'Siklus budidaya belum dimulai',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: logic.isLoading ? null : logic.startCycle,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            disabledBackgroundColor: Colors.grey[300],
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
              : const Text('Mulai Siklus'),
        ),
      ],
    );
  }

  Widget _buildActiveCycleState(PondFeedCycleLogic logic) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: logic.progressPercentage / 100,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            logic.isCycleEndingSoon ? Colors.orange : AppTheme.primaryColor,
          ),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Text(
            //   'Progress: ${logic.progressPercentage.toStringAsFixed(1)}%',
            //   style: const TextStyle(
            //     fontSize: 12,
            //     color: Colors.grey,
            //   ),
            // ),
            if (logic.isCycleEndingSoon)
              Text(
                '${logic.daysRemaining} hari lagi',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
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
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppTheme.primaryColor,
              size: 36,
            ),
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
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: logic.isLoading ? null : logic.stopCycle,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            disabledBackgroundColor: Colors.grey[300],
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
              : const Text('Hentikan Siklus'),
        ),
        // const SizedBox(height: 8),
        // TextButton(
        //   onPressed: logic.isLoading
        //       ? null
        //       : () {
                 
        //         //  logic.refresh(pondId);
        //         },
        //   child: const Text(
        //     'Refresh Data',
        //     style: TextStyle(
        //       color: AppTheme.primaryColor,
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
