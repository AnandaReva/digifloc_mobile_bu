import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';

class DigiFeedInfo extends StatelessWidget {
  final bool isInitLoading;
  final Map<String, dynamic>? feedDetailData;
  final VoidCallback onGiveFeedNowPressed;

  const DigiFeedInfo({
    super.key,
    required this.isInitLoading,
    this.feedDetailData,
    required this.onGiveFeedNowPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Kalau masih init loading, tampilkan spinner
    if (isInitLoading) {
      return _buildCard(
        title: 'DigiFeed',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    // Kalau data feed belum ada juga, tampilkan placeholder
    if (feedDetailData == null) {
      return _buildCard(
        title: 'DigiFeed',
        child: const Center(child: Text('Data feed belum tersedia')),
      );
    }

    final currentFeedWeight =
        feedDetailData!['current_feed_weight'] ?? '-';
    final feedCapacity = feedDetailData!['feed_capacity'] ?? '-';
    // final status = feedDetailData!['status'] ?? '1';
    final isWarning = currentFeedWeight < GlobalVar.feedCapacityLowerLimit;

    return _buildCard(
      title: 'DigiFeed',
      color: Colors.white,
      child: Column(
        children: [
          Row(
            // crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                Icons.set_meal,
                color: isWarning ? Colors.red : GlobalVar.primaryColor,
                size: 50,
              ),

              // const SizedBox(width: 12),

              Text(
                'Estimasi Sisa Pakan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500
                  ),
                // overflow: TextOverflow.ellipsis,
              ),

              Text(
                '$currentFeedWeight kg',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              // Expanded(
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       // Estimasi Sisa Pakan
              //       const Text(
              //         'Estimasi Sisa Pakan',
              //         style: TextStyle(fontSize: 14),
              //         overflow: TextOverflow.ellipsis,
              //       ),
              //       Text(
              //         '$currentFeedWeight kg',
              //         style: const TextStyle(
              //           fontSize: 18,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //       const SizedBox(height: 8),
              //       /*
              //       // Kapasitas Pakan
              //       const Text(
              //         'Kapasitas Pakan',
              //         style: TextStyle(fontSize: 14),
              //         overflow: TextOverflow.ellipsis,
              //       ),
              //       Text(
              //         '$feedCapacity kg',
              //         style: const TextStyle(
              //           fontSize: 18,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),*/
              //     ],
              //   ),
              // ),
            ],
          ),
          // const SizedBox(height: 1),
          ElevatedButton(
            onPressed: () {
              Logger.debug("'Berikan Pakan Sekarang' pushed.");
              onGiveFeedNowPressed();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text('Berikan Pakan Sekarang'),
          ),
        ],
      ),
    );
  }
}

// --- Card Helper ---
Widget _buildCard({
  required String title,
  String? subtitle,
  Color? color,
  required Widget child,
}) {
  return Card(
    color: color,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.w600),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey[600])),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}
