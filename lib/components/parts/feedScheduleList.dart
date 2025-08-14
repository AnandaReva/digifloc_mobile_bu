import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ScheduleListUI extends StatelessWidget {
  const ScheduleListUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FeedListLogic()..init(),
      child: Container(
        decoration: BoxDecoration(
          // gradient: LinearGradient(
          //   begin: Alignment.topCenter,
          //   end: Alignment.bottomCenter,
          //   colors: [Colors.blue.shade50, Colors.green.shade50],
          // ),
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: ScheduleListUIContent(),
        ),
      ),
    );
  }
}

class ScheduleListUIContent extends StatelessWidget {
  const ScheduleListUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<FeedListLogic>(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===================== Header & Controls =====================
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jadwal Pakan',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
            IconButton(
              icon: Icon(Icons.add, color: theme.primaryColor),
              onPressed: logic._addScheduleData,
              tooltip: 'Tambah jadwal',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ===================== Search & Filter =====================
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                value: logic.orderBy,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade400,
                      width: 1.0,
                    ),
                  ),
                ),
                style: theme.textTheme.bodyMedium,
                items: [
                  DropdownMenuItem(
                    value: 'schedule',
                    child: Text(
                      'Waktu Jadwal',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'scheduled_feed_weight',
                    child: Text(
                      'Berat Pakan',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                onChanged: (val) => logic.updateOrderBy(val ?? 'schedule'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => logic.updateSortType(
                logic.sortType == 'asc' ? 'desc' : 'asc',
              ),
              icon: Icon(
                logic.sortType == 'asc'
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: theme.primaryColor,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade400),
                ),
                padding: const EdgeInsets.all(12),
              ),

              tooltip: 'Urutan: ${logic.sortType == 'asc' ? 'Naik' : 'Turun'}',
            ),

            /*   IconButton(
              icon: Icon(Icons.refresh, color: theme.primaryColor),
              onPressed: _logic.init,
              tooltip: 'Refresh',
            ), */
          ],
        ),
        const SizedBox(height: 16),

        // ===================== Data Summary =====================
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              label: Text(
                'Jumlah data: ${logic.schedules.length} / ${logic.totalData}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
              backgroundColor: theme.primaryColor,
            ),
            Text(
              'Halaman ${logic.currentPage}/${logic.totalPages}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ===================== Schedule List =====================
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.isFetchingSchedules &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 200) {
                logic.loadMoreschedules();
              }
              return false;
            },
            child: logic.schedules.isEmpty && !logic.isFetchingSchedules
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada jadwal ditemukan',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount:
                        logic.schedules.length +
                        (logic.isFetchingSchedules ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= logic.schedules.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final schedule = logic.schedules[index];
                      final scheduleTime = schedule['schedule'] ?? 0;
                      final scheduleFeedWeight =
                          schedule['schedule_feed_weight'] ?? 0;
                      final scheduleDescription =
                          schedule['description'] ?? "Tidak ada deskripsi";

                      // Format timestamp to readable time
                      final formattedTime = DateFormat('HH:mm').format(
                        DateTime.fromMillisecondsSinceEpoch(
                          scheduleTime * 1000,
                        ),
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          borderRadius: BorderRadius.circular(14),
                          elevation: 2,
                          color: Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              // Add onTap functionality if needed
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formattedTime,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blue.shade800,
                                            ),
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: Colors.green.shade100,
                                              ),
                                            ),
                                            child: Text(
                                              '$scheduleFeedWeight Kg',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        Colors.green.shade800,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            tooltip: 'Hapus jadwal',
                                            onPressed: () {
                                              logic._deleteScheduleData(
                                                schedule["id"],context
                                              ); // sesuaikan ID
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),
                                  Text(
                                    scheduleDescription,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Chip(
      backgroundColor: color.withOpacity(0.1),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class FeedListLogic extends ChangeNotifier {
  // ========================== State ==========================
  String sortType = "desc"; // 'desc' atau 'asc'
  String orderBy = "schedule"; //  'schedule', 'scheduled_feed_weight'

  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;

  bool isFetchingSchedules = false;

  List<Map<String, dynamic>> schedules = [];

  bool _isDisposed = false;

  // ===================== Public Interface ====================

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void init() async {
    Logger.debug("FeedListLogic - init", "Initialize FeedListLogic");
    await _searchschedules();
  }

  void updateSortType(String newSortType) {
    sortType = newSortType;
    Logger.debug("FeedListLogic - updateSortType", "New sortType: $sortType");
    _searchschedules();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    Logger.debug("FeedListLogic - updateOrderBy", "New orderBy: $orderBy");
    _searchschedules();
  }

  void resetScroll() {
    Logger.debug(
      "FeedListLogic - resetScroll",
      "Resetting scroll & schedule data",
    );
    schedules.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  // ===================== Business Logic =======================

  Future<void> _searchschedules() async {
    Logger.debug(
      "_searchschedules",
      "Initiating search with params: "
          "orderBy: $orderBy, "
          "sortType: $sortType",
    );
    resetScroll();
    await loadMoreschedules();
  }

  Future<void> loadMoreschedules() async {
    if (isFetchingSchedules) {
      Logger.debug(
        "FeedListLogic - loadMoreschedules",
        "Still fetching, skipping",
      );
      return;
    }

    if (totalPages > 0 && lastFetchedPage >= totalPages) {
      Logger.debug(
        "FeedListLogic - loadMoreschedules",
        "Reached max pages: $totalPages",
      );
      return;
    }

    final nextPage = lastFetchedPage + 1;
    Logger.debug("FeedListLogic - loadMoreschedules", "Loading page $nextPage");

    final success = await _getScheduleList(nextPage);
    if (success) {
      lastFetchedPage = nextPage;
    }
  }

  // ===================== API =======================

  Future<bool> _getScheduleList(int pageNumber) async {
    if (GlobalVar.currPondId <= 0) return false;

    isFetchingSchedules = true;
    safeNotifyListeners();

    try {
      final params = {
        "unit_id": GlobalVar.currPondId,
        "order_by": orderBy,
        "sort_type": sortType,
        "page_number": pageNumber,
        "page_size": pageSize,
      };

      Logger.debug(
        "FeedListLogic - _getScheduleList",
        "Fetching schedules with params: $params",
      );

      final response = await RequestHelper.mainProcess(
        processName: "get_schedule_list",
        params: params,
      );

      Logger.debug("FeedListLogic - _getScheduleList", "Response: $response");

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (response["status"] != "success" || int.parse(errorCode) != 000) {
        Logger.debug(
          "FeedListLogic - _getScheduleList",
          "Error: ${response['error_message']}",
        );
        return false;
      }

      totalData = payload["total_data"];
      final List newSchedules = payload["schedule_list"] ?? [];

      for (var schedule in newSchedules) {
        if (!schedules.any((d) => d['id'] == schedule['id'])) {
          schedules.add(Map<String, dynamic>.from(schedule));
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;

      Logger.debug(
        "FeedListLogic - _getScheduleList",
        "Page $pageNumber loaded. Total pages: $totalPages",
      );
      safeNotifyListeners();
      return true;
    } catch (e, stackTrace) {
      Logger.debug(
        "FeedListLogic - _getScheduleList",
        "Exception: $e\n$stackTrace",
      );
      return false;
    } finally {
      isFetchingSchedules = false;
      safeNotifyListeners();
    }
  }

  Future<void> _addScheduleData() async {}

  Future<void> _deleteScheduleData(int scheduleId, BuildContext context) async {
    // Logger.debug("deleteScheduleData - scheduleIdParam: ", scheduleIdParam);
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text('Apakah Anda yakin ingin menghapus jadwal ini? Aksi ini tidak dapat dibatalkan.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (isConfirmed == null || !isConfirmed) {
      Logger.debug("deleteScheduleData", "User cancelled delete operation.");
      return;
    }

    try {
      const String processName = 'delete_schedule_data';

      final params = {
        "schedule_id": scheduleId,
        "pond_id": GlobalVar.currPondId,
      };

      Logger.debug("FeedListLogic - deleteScheduleData", "Sending params: $params");

      final response = await RequestHelper.mainProcess(
        processName: processName,
        params: params,
      );
      
      Logger.debug("FeedListLogic - deleteScheduleData", "Response: $response");

      if (response['payload'] != null && response['payload']['status'] == "success") {
        Logger.info("FeedListLogic - deleteScheduleData", "Schedule deleted successfully.");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jadwal berhasil dihapus.'), backgroundColor: Colors.green),
        );
        await _searchschedules();
      } else {
        Logger.error("FeedListLogic - deleteScheduleData", "Error: ${response['error_message'] ?? 'Unknown error'}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: ${response['error_message']}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      Logger.error("FeedListLogic - deleteScheduleData", "Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: Colors.red),
      );
    }
  }

}
