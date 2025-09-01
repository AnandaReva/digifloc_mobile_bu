import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PondActivityListUI extends StatelessWidget {
  const PondActivityListUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = PondActivityListLogic();
        Future.microtask(() => logic.init(context));
        return logic;
      },
      child: Container(
        child: const PondActivityListUIContent(),
      ),
    );
  }
}

class PondActivityListUIContent extends StatelessWidget {
  const PondActivityListUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondActivityListLogic>(context);
    final theme = Theme.of(context);

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===================== Header & Controls =====================
            _PondActivityListView(
              key: const ValueKey('listView'),
              logic: logic,
              theme: theme,
            ),
          ],
        ),
      ],
    );
  }
}

// Widget untuk Daftar Jadwal (kode yang sudah ada, dipindahkan ke sini)
class _PondActivityListView extends StatelessWidget {
  const _PondActivityListView({
    super.key,
    required this.logic,
    required this.theme,
  });

  final PondActivityListLogic logic;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ===================== Search & Filter =====================
        // Row(
        //   mainAxisSize: MainAxisSize.max,
        //   children: [
        //     SizedBox(
        //       width: 120, // dropdown orderBy lebih kecil
        //       child: DropdownButtonFormField<String>(
        //         value: logic.orderBy,
        //         decoration: InputDecoration(
        //           filled: true,
        //           fillColor: Colors.white,
        //           isDense: true,
        //           contentPadding: const EdgeInsets.symmetric(
        //             horizontal: 8,
        //             vertical: 6,
        //           ),
        //           border: OutlineInputBorder(
        //             borderRadius: BorderRadius.circular(10),
        //             borderSide: const BorderSide(
        //               color: Colors.green,
        //               width: 1.5,
        //             ),
        //           ),
        //         ),
        //         style: const TextStyle(fontSize: 11, color: Colors.black),
        //         items: const [
        //           DropdownMenuItem(
        //             value: 'timestamp',
        //             child: Text(
        //               'Waktu terakhir',
        //               style: TextStyle(fontSize: 12),
        //             ),
        //           ),
        //         ],
        //         onChanged: (val) => logic.updateOrderBy(val ?? 'timestamp'),
        //       ),
        //     ),
        //     const SizedBox(width: 5),
        //     SizedBox(
        //       width: 120, // dropdown activityType lebih ramping
        //       child: DropdownButtonFormField<String>(
        //         value: logic.activityType,
        //         decoration: InputDecoration(
        //           filled: true,
        //           fillColor: Colors.white,
        //           isDense: true,
        //           contentPadding: const EdgeInsets.symmetric(
        //             horizontal: 8,
        //             vertical: 6,
        //           ),
        //           border: OutlineInputBorder(
        //             borderRadius: BorderRadius.circular(10),
        //             borderSide: const BorderSide(
        //               color: Colors.green,
        //               width: 1.5,
        //             ),
        //           ),
        //         ),
        //         style: const TextStyle(fontSize: 11, color: Colors.black),
        //         items: const [
        //           DropdownMenuItem(
        //             value: '',
        //             child: Text('Semua', style: TextStyle(fontSize: 12)),
        //           ),
        //           DropdownMenuItem(
        //             value: 'register',
        //             child: Text('Didaftarkan', style: TextStyle(fontSize: 12)),
        //           ),
        //           DropdownMenuItem(
        //             value: 'update',
        //             child: Text('Diperbarui', style: TextStyle(fontSize: 12)),
        //           ),
        //           DropdownMenuItem(
        //             value: 'connect',
        //             child: Text('Terhubung', style: TextStyle(fontSize: 12)),
        //           ),
        //           DropdownMenuItem(
        //             value: 'disconnect',
        //             child: Text('Terputus', style: TextStyle(fontSize: 12)),
        //           ),
        //         ],
        //         onChanged: (val) => logic.updateActivityType(val ?? ''),
        //       ),
        //     ),
        //     const SizedBox(width: 5),
        //     SizedBox(
        //       width: 40,
        //       child: IconButton(
        //         onPressed: () => logic.updateSortType(
        //           logic.sortType == 'asc' ? 'desc' : 'asc',
        //         ),
        //         icon: Icon(
        //           logic.sortType == 'asc'
        //               ? Icons.arrow_upward
        //               : Icons.arrow_downward,
        //           color: Colors.blueAccent,
        //           size: 20,
        //         ),
        //         tooltip: 'Urutan: ${logic.sortType.toUpperCase()}',
        //       ),
        //     ),
        //   ],
        // ),
        // const SizedBox(height: 16),

        // ===================== Data Summary =====================
        // (Salin kode Row Data Summary Anda di sini)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              label: Text(
                'Jumlah data: ${logic.pondActivitys.length} / ${logic.totalData}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
              backgroundColor: GlobalVar.secondaryColor,
            ),
            // Text(
            //   'Halaman ${logic.currentPage}/${logic.totalPages}',
            //   style: theme.textTheme.bodySmall?.copyWith(
            //     color: Colors.grey.shade600,
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: 12),

        // ===================== PondActivity List =====================
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height,
          ),
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.isFetchingPondActivitys &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 200) {
                logic.loadMorepondActivitys();
              }
              return false;
            },
            child: logic.pondActivitys.isEmpty && !logic.isFetchingPondActivitys
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_activity,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada aktivitas perangkat ditemukan',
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
                        logic.pondActivitys.length +
                        (logic.isFetchingPondActivitys ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= logic.pondActivitys.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final pondActivity = logic.pondActivitys[index];
                      final timestamp = pondActivity['timestamp'] ?? 0;
                      final activity = pondActivity['activity'] ?? "-";
                      final description =
                          pondActivity['description'] ?? "Tidak ada deskripsi";
                      final actor = pondActivity['actor_full_name'] ?? "Sistem";

                      // ✅ Ambil nama aktivitas lokal, fallback ke nama asli jika tidak ada di map
                      final displayActivity =
                          logic.activityToLocalConversion[activity] ?? activity;

                      // Format timestamp
                      final formattedTime = DateFormat('dd/MM/yyyy HH:mm')
                          .format(
                            DateTime.fromMillisecondsSinceEpoch(
                              timestamp * 1000,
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
                              //  before/after modal
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // === Row Atas: Activity di Kiri, Timestamp di Kanan ===
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Gunakan displayActivity dari map konversi
                                      Chip(
                                        label: Text(
                                          displayActivity,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        backgroundColor: activity == "update"
                                            ? Colors.orange
                                            : activity == "connect"
                                            ? Colors.green
                                            : activity == "disconnect"
                                            ? Colors.red
                                            : Colors.blueGrey,
                                      ),

                                      // Timestamp kecil di kanan
                                      Text(
                                        formattedTime,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: Colors.grey.shade600,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  // Aktor
                                  Text(
                                    "Oleh: $actor",
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  // Deskripsi
                                  Text(
                                    description,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade800,
                                    ),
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
        ),
      ],
    );
  }
}

class PondActivityListLogic extends ChangeNotifier {
  String sortType = "desc";
  String orderBy = "timestamp";
  String activityType = "";
  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingPondActivitys = false;
  List<Map<String, dynamic>> pondActivitys = [];

  final activityToLocalConversion = {
    "register": "Pendaftaran",
    "update": "Pembaruan",
    "connect": "Terhubung",
    "disconnect": "Terputus",
    "delete_feed_schedule": "Hapus jadwal",
    "add_feed_schedule": "Menambahkan jadwal",
  };

  bool isInitialized = false;
  late BuildContext _context;

  Future<void> init(BuildContext context) async {
    if (isInitialized) return;
    isInitialized = true;
    _context = context;
    Logger.debug("PondActivityListLogic", "Initializing...");
    await _searchPondActivities();
  }

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  void updateSortType(String newSortType) {
    sortType = newSortType;
    _searchPondActivities();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    _searchPondActivities();
  }

  void updateActivityType(String newActivityType) {
    activityType = newActivityType;
    _searchPondActivities();
  }

  void resetScroll() {
    pondActivitys.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  Future<void> _searchPondActivities() async {
    resetScroll();
    await loadMorepondActivitys();
  }

  Future<void> loadMorepondActivitys() async {
    if (isFetchingPondActivitys ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }

    final nextPage = lastFetchedPage + 1;
    final success = await _getPondActivityList(nextPage);
    if (success) lastFetchedPage = nextPage;
  }

  Future<bool> _getPondActivityList(int pageNumber) async {
    if (GlobalVar.currPondId <= 0) return false;

    isFetchingPondActivitys = true;
    safeNotifyListeners();

    try {
      final params = {
        "pond_id": GlobalVar.currPondId,
        "order_by": orderBy,
        "sort_type": sortType,
        "page_number": pageNumber,
        "page_size": pageSize,
        "activity_type": activityType,
      };

      final response = await RequestHelper.mainProcess(
        processName: "get_pond_activity_list",
        params: params,
      );

      Logger.debug("_getPondActivityList - response", response);

      final errorCode = response['error_code'];
      if (response?["status"] != "success") {
        Provider.of<PondDetailPageLogic>(
          _context,
          listen: false,
        ).HandleProcessResponse(
          errorCode,
          "Gagal mendapatkan daftar aktivitas perangkat",
        );
        return false;
      }

      final payload = response['payload'];
      totalData = payload["total_data"];
      final List newPondActivitys = payload["activity_list"] ?? [];

      for (var pondActivity in newPondActivitys) {
        if (!pondActivitys.any((d) => d['id'] == pondActivity['id'])) {
          pondActivitys.add(Map<String, dynamic>.from(pondActivity));
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      Logger.debug("_getPondActivityList", "Exception: $e");
      Provider.of<PondDetailPageLogic>(
        _context,
        listen: false,
      ).HandleProcessResponse(
        "500",
        "Gagal mendapatkan daftar aktivitas perangkat",
      );
      return false;
    } finally {
      isFetchingPondActivitys = false;
      safeNotifyListeners();
    }
  }
}
