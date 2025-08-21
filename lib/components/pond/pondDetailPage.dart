import 'package:digifloc_mobile_service/components/parts/pondActivityList.dart';
import 'package:digifloc_mobile_service/components/parts/digiFeedInfo.dart';
import 'package:digifloc_mobile_service/components/schedule/addScheduleData.dart';
import 'package:digifloc_mobile_service/components/schedule/scheduleList.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import "package:digifloc_mobile_service/components/pond/realTimeMonitoring.dart";
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// =================================================================
// PUBLIC INTERFACE (Entry Point Widget)
// =================================================================

/// Main widget for displaying pond details
class PondDetailPage extends StatelessWidget {
  final int pondId;
  const PondDetailPage({super.key, required this.pondId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondDetailPageLogic()..init(pondId),
      builder: (context, child) {
        final logic = Provider.of<PondDetailPageLogic>(context);

        if (logic.isInitLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pondName = logic.pondDetailData?['name'] ?? "-";

        return Scaffold(
          appBar: AppBar(
            backgroundColor: GlobalVar.primaryColor,
            foregroundColor: Colors.white,
            title: Text(
              pondName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => logic.navigateToPondListPage(),
            ),
          ),
          body: const Padding(
            padding: EdgeInsets.all(16),
            child: PondDetailPageUI(),
          ),
          backgroundColor: Colors.grey[200],
        );
      },
    );
  }
}

// =================================================================
// UI LAYER (Presentation Components)
// =================================================================

/// Main UI component for pond details
class PondDetailPageUI extends StatelessWidget {
  const PondDetailPageUI({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondDetailPageLogic>(context, listen: true);

    if (logic.isInitLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (logic.pondDetailData == null) {
      return const Center(child: Text("Data not available"));
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Feed information section
          DigiFeedInfo(
            isInitLoading: logic.isInitLoading,
            feedDetailData: logic.feedDetailData,
            onGiveFeedNowPressed: () => logic.giveFeedNow(),
          ),
          const SizedBox(height: 16),

          // Schedule section header with toggle button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                logic.isAddingSchedule
                    ? 'Tambah Jadwal Pakan'
                    : 'Daftar Jadwal Pakan',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              CircleAvatar(
                backgroundColor: GlobalVar.primaryColor,
                child: IconButton(
                  icon: logic.isFetchingFeedDetail
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Icon(
                          logic.isAddingSchedule ? Icons.arrow_back : Icons.add,
                          color: GlobalVar.backgroundColor,
                        ),
                  onPressed: logic.isFetchingFeedDetail
                      ? null
                      : () => logic.toggleScheduleForm(),
                  tooltip: logic.isAddingSchedule
                      ? 'Back to Schedule List'
                      : 'Add Schedule',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Schedule list or form with animation - FIXED: Added constrained height
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 200, maxHeight: 400),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: logic.isAddingSchedule
                  ? const AddScheduleUI(key: ValueKey('addForm'))
                  : const ScheduleListUI(key: ValueKey('listView')),
            ),
          ),

          const SizedBox(height: 16),

          // Real-time monitoring section
          RealTimeMonitoringUI(),

          const SizedBox(height: 16),

          // Cultivation cycle information
          _CultivationCycleCard(pond: logic.pondDetailData!),

          const SizedBox(height: 16),

          // Feed settings section
          _FeedSettingsCard(),

          const SizedBox(height: 16),

          // Activity list section
          PondActivityListUI(),
        ],
      ),
    );
  }
}

// =================================================================
// UI COMPONENTS (Reusable Widgets)
// =================================================================

/// Helper widget for creating consistent card layouts
Widget _buildCard({
  required String title,
  String? subtitle,
  required Widget child,
}) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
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

/// Displays cultivation cycle information
class _CultivationCycleCard extends StatelessWidget {
  final Map<String, dynamic> pond;
  const _CultivationCycleCard({required this.pond});

  @override
  Widget build(BuildContext context) {
    final cycleData = pond['cycle'];
    final startDateStr = cycleData?['start_date'];

    if (startDateStr == null) {
      return _buildCard(
        title: 'Cultivation Cycle',
        subtitle: 'Cycle not started yet',
        child: ElevatedButton(
          onPressed: () {
            /* TODO: Implement start cycle functionality */
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: GlobalVar.primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Start Cycle'),
        ),
      );
    }

    final startDate = DateTime.parse(startDateStr);
    final endDate = DateTime.parse(cycleData['estimated_end_date']);
    final dayCount = DateTime.now().difference(startDate).inDays + 1;
    final dateFormat = DateFormat('d MMMM yyyy', 'id_ID');

    return _buildCard(
      title: 'Cultivation Cycle',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CycleDateInfo(
                label: 'Day $dayCount',
                date: dateFormat.format(startDate),
              ),
              const Icon(Icons.arrow_forward, color: GlobalVar.primaryColor),
              _CycleDateInfo(
                label: 'Day ${endDate.difference(startDate).inDays + 1}',
                date: dateFormat.format(endDate),
                alignRight: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              /* TODO: Implement stop cycle functionality */
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Stop Cycle'),
          ),
        ],
      ),
    );
  }
}

/// Displays date information for cultivation cycle
class _CycleDateInfo extends StatelessWidget {
  final String label;
  final String date;
  final bool alignRight;

  const _CycleDateInfo({
    required this.label,
    required this.date,
    this.alignRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(date, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}

/// Displays feed settings options
class _FeedSettingsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _buildCard(
      title: 'Feed Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSettingsButton('Calibrate Feed Weight', () {}),
          const SizedBox(height: 8),
          _buildSettingsButton('Change Feed Weight', () {}),
          const SizedBox(height: 8),
          _buildSettingsButton('Add New Feed Weight', () {}),
        ],
      ),
    );
  }

  Widget _buildSettingsButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: GlobalVar.primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(text),
    );
  }
}

// =================================================================
// BUSINESS LOGIC LAYER (State Management)
// =================================================================

/// Manages state and business logic for the Pond Detail page
class PondDetailPageLogic extends ChangeNotifier {
  Map<String, dynamic>? pondDetailData;
  Map<String, dynamic>? feedDetailData;
  bool isInitLoading = false;
  bool isAddingSchedule = false;
  bool isFetchingFeedDetail = false;

  /// Navigates back to the pond list page
  void navigateToPondListPage() {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  /// Handles the "Feed Now" action
  void giveFeedNow() {
    Logger.debug("PondDetailPageLogic: giveFeedNow() called.");
    // TODO: Implement feed dispensing logic
  }

  /// Initializes the page data
  void init(int pondId) async {
    if (pondId <= 0) return;

    isInitLoading = true;
    notifyListeners();

    await Future.wait([_fetchPondDetail(pondId), _fetchFeedDetail(pondId)]);

    isInitLoading = false;
    notifyListeners();
  }

  /// Toggles between schedule list and add schedule form
  void toggleScheduleForm() {
    isAddingSchedule = !isAddingSchedule;
    notifyListeners();
  }

  // =================================================================
  // API LAYER (Data Fetching)
  // =================================================================

  /// Fetches pond details from the API
  Future<void> _fetchPondDetail(int pondIdParam) async {
    try {
      final params = {"pond_id": pondIdParam};
      final response = await RequestHelper.mainProcess(
        processName: "get_pond_detail",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload != null &&
          payload["status"] == "success" &&
          errorCode == "000000") {
        pondDetailData = Map<String, dynamic>.from(payload['pond_detail']);
        Logger.debug("_fetchPondDetail - pondDetailData: ", pondDetailData);
      } else {
        Logger.debug("_fetchPondDetail", "Error: ${response['error_message']}");
      }
    } catch (e) {
      Logger.debug("_fetchPondDetail", "Exception: $e");
    }
  }

  /// Fetches feed details from the API
  Future<void> _fetchFeedDetail(int pondIdParam) async {
    try {
      final params = {"pond_id": pondIdParam};
      final response = await RequestHelper.mainProcess(
        processName: "get_feed_detail",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload != null &&
          payload["status"] == "success" &&
          errorCode == "000000") {
        feedDetailData = Map<String, dynamic>.from(payload['feed_detail']);
        Logger.debug("_fetchFeedDetail - feedDetailData: ", feedDetailData);
      } else {
        Logger.debug("_fetchFeedDetail", "Error: ${response['error_message']}");
      }
    } catch (e) {
      Logger.debug("_fetchFeedDetail", "Exception: $e");
    }
  }
}

/*
// CONTOH API RESPONSE YANG DIHARAPKAN UNTUK UI BARU
process: get_pond_detail
params: { "pond_id" : 12 }

//response
 "payload": {
    "status": "success",
    "pond_detail": {
      "id": 123,
      "name": "Kolam Lele Pak Budi",
      "status": 1,
      "address": "Jl. Ikan Hias No. 7",
      "last_timestamp": 1723260000,
      "data": "{\"type\": \"lele\", \"volume\": 5000}",
      "province": "Jawa Barat",
      "city": "Bandung",
      "feed_id": 45,
      "feed_capacity": 200.5,
      "feed_current_weight": 150.3,
      "feed_dispense_weight": 5.0,
      "schedule_id": 78,
      "schedule_count": 3,
      "scheduled_feed_weight": 15.0
    }
  }
*/
