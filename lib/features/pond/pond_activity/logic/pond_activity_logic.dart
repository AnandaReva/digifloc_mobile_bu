import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/pond_activity/model/pond_activity_model.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/model/pond_detail_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondActivityLogic extends ChangeNotifier {
  String sortType = "desc";
  String orderBy = "timestamp";
  String activityType = "";
  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingPondActivities = false;

  List<PondActivityModel> pondActivities = [];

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
    Logger.debug("PondActivityLogic", "Initializing...");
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
    pondActivities.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  Future<void> _searchPondActivities() async {
    resetScroll();
    await loadMorePondActivities();
  }

  Future<void> loadMorePondActivities() async {
    if (isFetchingPondActivities ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }

    final nextPage = lastFetchedPage + 1;
    final success = await _getPondActivityList(nextPage);
    if (success) lastFetchedPage = nextPage;
  }

  Future<bool> _getPondActivityList(int pageNumber) async {
    final pondDetail = Provider.of<PondDetailLogic>(_context, listen: false)
        .pondDetailData as PondDetailModel?;

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.debug("_getPondActivityList", "Invalid pond detail");
      return false;
    }

    isFetchingPondActivities = true;
    safeNotifyListeners();

    try {
      final api = ApiMainService();
      final repo = PondRepository(api);

      final response = await repo.getPondActivityList(
        pondId: pondDetail.id,
        orderBy: orderBy,
        sortType: sortType,
        pageNumber: pageNumber,
        pageSize: pageSize,
        activityType: activityType,
      );

      Logger.debug("_getPondActivityList - response", response);

      if (response["status"] != "success") {
        Provider.of<PondDetailLogic>(_context, listen: false)
            .HandleProcessResponse(
          response['error_code'],
          "Gagal mendapatkan daftar aktivitas perangkat",
        );
        return false;
      }

      final payload = response['payload'];
      totalData = payload["total_data"];
      final List newPondActivities = payload["activity_list"] ?? [];

      for (var activity in newPondActivities) {
        final activityModel = PondActivityModel.fromJson(activity);
        if (!pondActivities.any((d) => d.id == activityModel.id)) {
          pondActivities.add(activityModel);
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      Logger.debug("_getPondActivityList", "Exception: $e");
      Provider.of<PondDetailLogic>(_context, listen: false)
          .HandleProcessResponse(
        "500",
        "Gagal mendapatkan daftar aktivitas perangkat",
      );
      return false;
    } finally {
      isFetchingPondActivities = false;
      safeNotifyListeners();
    }
  }
}
