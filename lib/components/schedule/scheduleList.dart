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
        Future.microtask(
          () => logic.init(context),
        );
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
            // ===================== Search & Filter =====================
            // Row(
            //   children: [
            //     Flexible(
            //       fit: FlexFit.loose,
            //       child: DropdownButtonFormField<String>(
            //         value: logic.orderBy,
            //         decoration: InputDecoration(
            //           filled: true,
            //           fillColor: Colors.white,
            //           isDense: true,
            //           contentPadding: const EdgeInsets.symmetric(
            //             horizontal: 16,
            //             vertical: 12,
            //           ),
            //           border: OutlineInputBorder(
            //             borderRadius: BorderRadius.circular(12),
            //             borderSide: BorderSide(
            //               color: theme.primaryColor,
            //               width: 1.5,
            //             ),
            //           ),
            //           enabledBorder: OutlineInputBorder(
            //             borderRadius: BorderRadius.circular(12),
            //             borderSide: BorderSide(
            //               color: Colors.grey.shade400,
            //               width: 1.0,
            //             ),
            //           ),
            //         ),
            //         style: theme.textTheme.bodyMedium,
            //         items: const [
            //           DropdownMenuItem(
            //             value: 'schedule',
            //             child: Text('Waktu Jadwal'),
            //           ),
            //           DropdownMenuItem(
            //             value: 'scheduled_feed_weight',
            //             child: Text('Berat Pakan'),
            //           ),
            //         ],
            //         onChanged: (val) =>
            //             logic.updateOrderBy(val ?? 'schedule'),
            //       ),
            //     ),
            //     const SizedBox(width: 8),
            //     IconButton(
            //       onPressed: () => logic.updateSortType(
            //         logic.sortType == 'asc' ? 'desc' : 'asc',
            //       ),
            //       icon: Icon(
            //         logic.sortType == 'asc'
            //             ? Icons.arrow_upward
            //             : Icons.arrow_downward,
            //         color: theme.primaryColor,
            //       ),
            //       style: IconButton.styleFrom(
            //         backgroundColor: Colors.white,
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(12),
            //           side: BorderSide(color: Colors.grey.shade400),
            //         ),
            //         padding: const EdgeInsets.all(12),
            //       ),
            //       tooltip:
            //           'Urutan: ${logic.sortType == 'asc' ? 'Naik' : 'Turun'}',
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 16),

            // ===================== Data Summary =====================
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Chip(
            //       label: Text(
            //         'Jumlah data: ${logic.schedules.length} / ${logic.totalData}',
            //         style: theme.textTheme.bodySmall?.copyWith(
            //           color: Colors.white,
            //         ),
            //       ),
            //       backgroundColor: theme.primaryColor,
            //     ),
            //     Text(
            //       'Halaman ${logic.currentPage}/${logic.totalPages}',
            //       style: theme.textTheme.bodySmall?.copyWith(
            //         color: Colors.grey.shade600,
            //       ),
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 12),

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
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final schedule = logic.schedules[index];
                        final scheduleTime = schedule['schedule'] ?? "";
                        final scheduleFeedWeight =
                            schedule['schedule_feed_weight'] ?? 0;
                        final scheduleDescription =
                            schedule['description'] ??
                            "Tidak ada deskripsi";

                        return Container(
                          // margin: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            borderRadius: BorderRadius.circular(15),
                            // elevation: 2,
                            
                            color: GlobalVar.backgroundColor,
                            child: InkWell(
                              // borderRadius: BorderRadius.circular(14),
                              onTap: () {},
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(2, 0, 2, 0),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 70,
                                              alignment: Alignment.center, 
                                              padding: 
                                                const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                // decoration: BoxDecoration(
                                                //   border: Border.all(
                                                //     color: GlobalVar.primaryColor
                                                //       .withOpacity(0.5),
                                                //   )
                                                // ),
                                              child: Text(
                                                scheduleTime,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          GlobalVar.secondaryColor,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              scheduleDescription,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.grey.shade700,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment:MainAxisAlignment.end,
                                          children: [
                                            Container(
                                              width: 65,
                                              alignment: Alignment.center,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              // decoration: BoxDecoration(
                                              //   color:
                                              //       Colors.green.shade50,
                                              //   borderRadius:
                                              //       BorderRadius.circular(
                                              //         8,
                                              //       ),
                                              //   border: Border.all(
                                              //     color: Colors
                                              //         .green
                                              //         .shade100,
                                              //   ),
                                              // ),
                                              child: Text(
                                                '$scheduleFeedWeight Kg',
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color: Colors
                                                          .green
                                                          .shade800,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                            // const SizedBox(width: 8),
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
                                                    >(
                                                      context,
                                                      listen: false,
                                                    );
                                                final scheduleListLogic =
                                                    Provider.of<
                                                      ScheduleListLogic
                                                    >(
                                                      context,
                                                      listen: false,
                                                    );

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
                                    const Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color.fromARGB(255, 206, 204, 204),
                                    ),
                                  ],
                                ),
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
        "pond_id": GlobalVar.currPondId,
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
}
