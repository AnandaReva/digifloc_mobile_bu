
import 'package:digifloc_mobile_service/core/utils/logger.dart' show Logger;
import 'package:flutter/material.dart';

class PondActivityLogic extends ChangeNotifier {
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
      if (response["status"] != "success") {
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
