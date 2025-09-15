import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/pond_list/models/pond_list_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PondListPageLogic extends ChangeNotifier {
  final repo = PondRepository(ApiMainService());

  PondListModel state = PondListModel();

  Timer? _pollingTimer;

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "[PondListPageLogic] - safeNotifyListeners - error",
        "$e\n$stackTrace",
      );
    }
  }

  /// =================== Public Interface ===================
  void init() async {
    Logger.debug("[PondListPageLogic] - init", "Initializing logic...");
    searchPonds();
    _startPollingPondList();
  }

  /// 🔹 Helper Popup dengan log otomatis
  void ShowPopup(
    BuildContext context, {
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    Logger.debug(
      "[PondListPageLogic] - $caller - showPopup",
      "status=$status | title=$title | message=$message",
    );

    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  void updateSortType(String newSortType) {
    state = state.copyWith(sortType: newSortType);
    safeNotifyListeners();
    searchPonds();
  }

  void updateOrderBy(String newOrderBy) {
    state = state.copyWith(orderBy: newOrderBy);
    searchPonds();
  }

  void updateStatus(int? newStatus) {
    state = state.copyWith(status: newStatus);
    searchPonds();
  }

  void updateProvinceFilter(int? newProvinceFilter) {
    state = state.copyWith(provinceFilter: newProvinceFilter);
  }

  void updateCityFilter(int? newCityFilter) {
    state = state.copyWith(cityFilter: newCityFilter);
    searchPonds();
  }

  void updateFilter(String newFilter) {
    state = state.copyWith(filter: newFilter);
  }

  void resetScroll() {
    state = state.copyWith(
      ponds: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    safeNotifyListeners();
  }

  void toPondDetail(int pondId) {
    Logger.debug("[PondListPageLogic] - toPondDetail", "currpondId: $pondId");

    final appRouter = AppRouter(isAuthenticated: true);
    appRouter.router.push("/pond-detail/$pondId"); // <-- pakai pondId
  }

  /// =================== API / Repository ===================
  Future<int> _getOrganizationId() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataRaw = prefs.getString("user_data");
    if (userDataRaw != null) {
      final userData = jsonDecode(userDataRaw);
      return int.tryParse(userData['organization_id'].toString()) ?? 0;
    }
    return 0;
  }

  /// =================== Pond List ===================
  void searchPonds([BuildContext? context]) {
    resetScroll();
    if (context != null) {
      loadMorePonds(context);
    }
  }

  Future<void> loadMorePonds(BuildContext context) async {
    if (state.isFetchingPonds) return;
    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages) {
      Logger.debug(
        "[PondListPageLogic] - loadMorePonds",
        "Semua halaman sudah di-load",
      );
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    final orgId = await _getOrganizationId();
    if (orgId <= 0) {
      Logger.error(
        "[PondListPageLogic] - loadMorePonds",
        "OrganizationId invalid ($orgId)",
      );
      return;
    }

    state = state.copyWith(isFetchingPonds: true);
    safeNotifyListeners();

    try {
      Logger.debug(
        "[PondListPageLogic] - loadMorePonds",
        "Fetching ponds for page=$nextPage",
      );
      final response = await repo.getPondList(
        organizationId: orgId,
        pageNumber: nextPage,
        pageSize: state.pageSize,
        filter: state.filter,
        orderBy: state.orderBy,
        st: state.status,
        sortType: state.sortType,
        cityId: state.cityFilter,
      );

      final payload = response['payload'];
      if (payload?["status"] != "success") {
        Logger.error(
          "[PondListPageLogic] - loadMorePonds",
          "Response status invalid: ${payload?["status"]}",
        );
        ShowPopup(
          context,
          status: "error",
          title: "Gagal Memuat Data",
          message: "Terjadi kesalahan saat mengambil data kolam",
        );
        return;
      }

      final newPonds = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );
      final allPonds = List<Map<String, dynamic>>.from(state.ponds)
        ..addAll(newPonds);

      final totalData = payload['total_data'] ?? state.totalData;
      final totalPages = (totalData / state.pageSize).ceil();

      Logger.info(
        "[PondListPageLogic] - loadMorePonds",
        "Berhasil fetch ${newPonds.length} ponds",
      );

      state = state.copyWith(
        ponds: allPonds,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: nextPage,
        lastFetchedPage: nextPage,
      );
    } catch (e) {
      Logger.error("[PondListPageLogic] - loadMorePonds", "Exception: $e");
      ShowPopup(
        context,
        status: "error",
        title: "Gagal Memuat Data",
        message: "Terjadi kesalahan saat mengambil data kolam",
      );
    } finally {
      state = state.copyWith(isFetchingPonds: false);
      safeNotifyListeners();
    }
  }

  /// =================== Polling ===================
  Future<void> _refreshPondList() async {
    searchPonds();
  }

  void _startPollingPondList() {
    _pollingTimer?.cancel();

    _pollingTimer = Timer.periodic(
      const Duration(seconds: 30), // sesuaikan interval
      (_) async => _refreshPondList(),
    );
  }
}
