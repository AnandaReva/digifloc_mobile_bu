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

          return FeedCycleUiContent(currPondData: currPondData);
        },
      ),
    );
  }
}

class FeedCycleUiContent extends StatelessWidget {
  final Map<String, dynamic> currPondData;
  const FeedCycleUiContent({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondFeedCycleLogic>(context, listen: true);
    final int pondId = currPondData["id"] as int;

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
              _buildNotStartedState(context, logic, pondId),
            ] else ...[
              _buildActiveCycleState(context, logic, pondId),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotStartedState(BuildContext context, PondFeedCycleLogic logic, int pondId) {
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
          onPressed: logic.isLoading ? null : () => logic.startCycle(pondId),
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

  Widget _buildActiveCycleState(BuildContext context, PondFeedCycleLogic logic, int pondId) {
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
                const Text(
                  'Hari 1',
                  style: TextStyle(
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
                  'Hari ${logic.runningDay}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  logic.currentDateFormatted,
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
          onPressed: logic.isLoading ? null : () => logic.stopCycle(pondId),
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
      ],
    );
  }
}
