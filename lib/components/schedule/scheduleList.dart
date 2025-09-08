import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ScheduleListUI extends StatelessWidget {
  const ScheduleListUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = ScheduleListLogic();
        Future.microtask(() => logic.init(context));
        return logic;
      },
      child: const ScheduleListUIContent(),
    );
  }
}

class ScheduleListUIContent extends StatelessWidget {
  const ScheduleListUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<ScheduleListLogic>(context);
    final theme = Theme.of(context);

    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 8),

            // ===================== Schedule List =====================
            NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (!logic.isFetchingSchedules &&
                    scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                  logic.loadMoreSchedules();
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
                          const SizedBox(height: 16),
                        ],
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          logic.schedules.length +
                          (logic.isFetchingSchedules ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= logic.schedules.length) {
                          return const Padding(
                            padding: EdgeInsets.all(5),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final schedule = logic.schedules[index];
                        final scheduleTime = schedule['schedule'] ?? "";
                        final scheduleFeedWeight =
                            schedule['schedule_feed_weight'] ?? 0;
                        final scheduleDescription =
                            schedule['description'] ?? "Tidak ada deskripsi";

                        return Container(
                          // margin: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            borderRadius: BorderRadius.circular(15),

                            // elevation: 2,
                            color: GlobalVar.backgroundColor,
                            child: InkWell(
                              onTap: () {
                                logic.toggleExpanded(schedule['id']);
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // === Baris utama: Jam, deskripsi pendek, feed weight, delete ===
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 70,
                                            alignment: Alignment.center,
                                            child: Text(
                                              scheduleTime,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: GlobalVar
                                                        .secondaryColor,
                                                  ),
                                            ),
                                          ),

                                          // deskripsi pendek saja
                                          if (!logic.isExpanded(
                                            schedule['id'],
                                          )) ...[
                                            Text(
                                              (scheduleDescription.length > 10
                                                  ? "${scheduleDescription.substring(0, 10)}..."
                                                  : scheduleDescription),
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        GlobalVar.textPrimary,
                                                  ),
                                            ),
                                          ],
                                        ],
                                      ),

                                      // === Bagian kanan ===
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Container(
                                            width: 65,
                                            alignment: Alignment.center,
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
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.red,
                                            ),
                                            tooltip: 'Hapus jadwal',
                                            onPressed: () {
                                              final pondLogic =
                                                  Provider.of<
                                                    PondDetailPageLogic
                                                  >(context, listen: false);
                                              final scheduleListLogic =
                                                  Provider.of<
                                                    ScheduleListLogic
                                                  >(context, listen: false);

                                              pondLogic.HandleConfirmation(
                                                title: "Hapus Jadwal",
                                                message:
                                                    "Apakah kamu yakin ingin menghapus jadwal ini?",
                                                status: "warning",
                                                onConfirm: () async {
                                                  Logger.info(
                                                    "HandleConfirmation",
                                                    "User menekan KONFIRMASI",
                                                  );
                                                  scheduleListLogic
                                                      .deleteSchedule(
                                                        schedule['id'],
                                                      );
                                                },
                                                onCancel: () {
                                                  Logger.info(
                                                    "HandleConfirmation",
                                                    "User menekan BATAL",
                                                  );
                                                },
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // === Jika expanded, tampilkan deskripsi lengkap di bawah row ===
                                  if (logic.isExpanded(schedule['id'])) ...[
                                    SizedBox(height: 5),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                      ), // biar rata setelah jam
                                      child: Text(
                                        scheduleDescription,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: GlobalVar.textPrimary,
                                            ),
                                      ),
                                    ),
                                  ],

                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: GlobalVar.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class ScheduleListLogic extends ChangeNotifier {
  bool isInitialized = false;

  late BuildContext _context;

  String sortType = "desc";
  String orderBy = "schedule";
  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingSchedules = false;
  bool isDeletingSchedule = false;
  List<Map<String, dynamic>> schedules = [];

  /// ================= INIT =================
  Future<void> init(BuildContext context) async {
    if (isInitialized) return;
    isInitialized = true;

    _context = context; // ✅ Simpan context untuk API & Provider
    Logger.debug("ScheduleListLogic", "Initializing...");
    await _searchSchedules();
  }

  /// ================= SAFE NOTIFY =================
  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (_) {}
  }

  /// ================= SORT & FILTER =================
  void updateSortType(String newSortType) {
    sortType = newSortType;
    _searchSchedules();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    _searchSchedules();
  }

  void resetScroll() {
    schedules.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  /// ================= SEARCH SCHEDULES =================
  Future<void> _searchSchedules() async {
    resetScroll();
    await loadMoreSchedules();
  }

  Future<void> loadMoreSchedules() async {
    if (isFetchingSchedules ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }

    final nextPage = lastFetchedPage + 1;
    final success = await _getScheduleList(nextPage);
    if (success) lastFetchedPage = nextPage;
  }

  /// ================= GET SCHEDULE LIST =================
  Future<bool> _getScheduleList(int pageNumber) async {
    if (GlobalVar.currPondId <= 0) return false;
    isFetchingSchedules = true;
    safeNotifyListeners();

    try {
      final params = {
        "pond_id": GlobalVar.currPondId,
        "order_by": "schedule",
        "sort_type": "asc",
        "page_number": pageNumber,
        "page_size": pageSize,
      };

      final response = await RequestHelper.mainProcess(
        processName: "get_schedule_list",
        params: params,
      );

      final errorCode = response['error_code'];
      if (response?["status"] != "success") {
        Provider.of<PondDetailPageLogic>(
          _context, // ✅ Gunakan context tersimpan
          listen: false,
        ).HandleProcessResponse(
          errorCode,
          "Gagal mendapatkan daftar jadwal pakan",
        );
        return false;
      }

      final payload = response['payload'];
      totalData = payload["total_data"];
      final List newSchedules = payload["schedule_list"] ?? [];

      for (var schedule in newSchedules) {
        if (!schedules.any((d) => d['id'] == schedule['id'])) {
          schedules.add(Map<String, dynamic>.from(schedule));
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      Provider.of<PondDetailPageLogic>(
        _context,
        listen: false,
      ).HandleProcessResponse("500", "Gagal mendapatkan daftar jadwal pakan");
      return false;
    } finally {
      isFetchingSchedules = false;
      safeNotifyListeners();
    }
  }

  /// ================= DELETE SCHEDULE =================

  void deleteSchedule(int scheduleId) {
    _deleteScheduleData(scheduleId);
  }

  Future<bool> _deleteScheduleData(int scheduleId) async {
    isDeletingSchedule = true;
    safeNotifyListeners();

    try {
      final params = {
        "schedule_id": scheduleId,
        "pond_id":  GlobalVar.currPondId
      };

      final response = await RequestHelper.mainProcess(
        processName: "delete_schedule_data",
        params: params,
      );

      Logger.debug("_deleteScheduleData", "Sending params: $params");
      Logger.debug("_deleteScheduleData", "Response: $response");

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload?["status"] != "success") {
        Provider.of<PondDetailPageLogic>(
          _context,
          listen: false,
        ).HandleProcessResponse(errorCode, "gagal menghapus jadwal pakan");

        return false;
      }

      schedules.removeWhere((item) => item["id"] == scheduleId);

      Provider.of<PondDetailPageLogic>(
        _context,
        listen: false,
      ).HandleProcessResponse("000", "Berhasil menghapus jadwal pakan");

      safeNotifyListeners();
      return true;
    } catch (e) {
      Logger.debug("_deleteScheduleData", "Exception: $e");
      Provider.of<PondDetailPageLogic>(
        _context,
        listen: false,
      ).HandleProcessResponse("500", "Gagal menghapus jadwal pakan");
      return false;
    } finally {
      isDeletingSchedule = false;
      safeNotifyListeners();
    }
  }

  /* TAP LOGIC */
  /// Track expanded state per schedule ID
  final Set<int> _expandedSchedules = {};

  bool isExpanded(int scheduleId) => _expandedSchedules.contains(scheduleId);

  void toggleExpanded(int scheduleId) {
    if (_expandedSchedules.contains(scheduleId)) {
      _expandedSchedules.remove(scheduleId);
    } else {
      _expandedSchedules.add(scheduleId);
    }
    safeNotifyListeners();
  }
}
