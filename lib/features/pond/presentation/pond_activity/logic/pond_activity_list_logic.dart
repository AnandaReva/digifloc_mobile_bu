import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_activity_list_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondActivityListLogic extends ChangeNotifier {
  PondActivityListModel state = PondActivityListModel();

  final activityToLocalConversion = const {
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
    Logger.debug("[PondActivityListLogic] - init", "Initializing...");
    await _searchPondActivities();
  }

  void ShowPopup(
    BuildContext context, {
    required String status,
    required String title,
    required String message,
  }) {
    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  void updateSortType(String newSortType) {
    state = state.copyWith(sortType: newSortType);
    _searchPondActivities();
  }

  void updateOrderBy(String newOrderBy) {
    state = state.copyWith(orderBy: newOrderBy);
    _searchPondActivities();
  }

  void updateActivityType(String newActivityType) {
    state = state.copyWith(activityType: newActivityType);
    _searchPondActivities();
  }

  void resetScroll() {
    state = state.copyWith(
      pondActivities: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    safeNotifyListeners();
  }

  Future<void> _searchPondActivities() async {
    resetScroll();
    await loadMorePondActivities();
  }

  Future<void> loadMorePondActivities() async {
    if (state.isFetchingPondActivities ||
        (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages)) {
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    final success = await _getPondActivityList(nextPage);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage);
    }
  }

  Future<bool> _getPondActivityList(int pageNumber) async {
    final pondDetail = Provider.of<PondDetailLogic>(
      _context,
      listen: false,
    ).pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.debug(
        "[PondActivityListLogic] - _getPondActivityList",
        "Invalid pond detail.id",
      );
      return false;
    }

    state = state.copyWith(isFetchingPondActivities: true);
    safeNotifyListeners();

    try {
      final api = ApiMainService();
      final repo = PondRepository(api);

      final response = await repo.getPondActivityList(
        pondId: pondDetail.id,
        orderBy: state.orderBy,
        sortType: state.sortType,
        pageNumber: pageNumber,
        pageSize: state.pageSize,
        activityType: state.activityType,
      );

      Logger.debug(
        "[PondActivityListLogic] - _getPondActivityList response",
        response,
      );

      if (response["status"] != "success") {
        ShowPopup(
          _context,
          status: "error",
          title: "Gagal Memuat Aktivitas",
          message: "Gagal mendapatkan daftar aktivitas perangkat",
        );
        return false;
      }

      final payload = response['payload'];
      final totalData = payload["total_data"] ?? state.totalData;

      // Convert list JSON ke List<PondActivityModel>
      final newActivities = PondActivityListModel.fromJsonList(
        payload["activity_list"] ?? [],
      );

      // Gabungkan dengan state lama
      final updatedList = [...state.pondActivities, ...newActivities];

      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        pondActivities: updatedList,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
        lastFetchedPage: pageNumber,
      );

      return true;
    } catch (e, stackTrace) {
      Logger.debug(
        "[PondActivityListLogic] - _getPondActivityList",
        "Exception: $e\nStackTrace: $stackTrace",
      );
      ShowPopup(
        _context,
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal mendapatkan daftar aktivitas perangkat",
      );
      return false;
    } finally {
      state = state.copyWith(isFetchingPondActivities: false);
      safeNotifyListeners();
    }
  }
}
