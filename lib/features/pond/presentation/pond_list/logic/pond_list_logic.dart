import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_list_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PondListLogic extends ChangeNotifier {
  final repo = PondRepository(ApiMainService());

  PondListModel state = PondListModel();

  Timer? _pollingTimer;

  @override
  void dispose() {
    Logger.debug(
      "[PondListLogic] - dispose",
      "START - Disposing PondListLogic",
    );
    _pollingTimer?.cancel();
    Logger.debug("[PondListLogic] - dispose", "Polling timer cancelled");
    super.dispose();
    Logger.debug("[PondListLogic] - dispose", "END - Disposed successfully");
  }

  void safeNotifyListeners() {
    try {
      Logger.debug(
        "[PondListLogic] - safeNotifyListeners",
        "START - Notifying listeners",
      );
      notifyListeners();
      Logger.debug(
        "[PondListLogic] - safeNotifyListeners",
        "END - Listeners notified successfully",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "[PondListLogic] - safeNotifyListeners",
        "Error notifying listeners: $e\n$stackTrace",
      );
    }
  }

  /// =================== Public Interface ===================
  void init() async {
    Logger.debug(
      "[PondListLogic] - init",
      "==========================================",
    );
    Logger.debug(
      "[PondListLogic] - init",
      "START - Initializing PondListLogic",
    );

    searchPonds();
    _startPollingPondList();

    Logger.debug("[PondListLogic] - init", "END - Initialization completed");
    Logger.debug(
      "[PondListLogic] - init",
      "==========================================",
    );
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
      "[PondListLogic] - ShowPopup",
      "START - Caller: $caller, Status: $status, Title: $title",
    );

    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );

    Logger.debug("[PondListLogic] - ShowPopup", "END - Popup shown");
  }

  void updateSortType(String newSortType) {
    Logger.debug(
      "[PondListLogic] - updateSortType",
      "START - New sort type: $newSortType",
    );

    state = state.copyWith(sortType: newSortType);
    safeNotifyListeners();
    searchPonds();

    Logger.debug("[PondListLogic] - updateSortType", "END - Sort type updated");
  }

  void updateOrderBy(String newOrderBy) {
    Logger.debug(
      "[PondListLogic] - updateOrderBy",
      "START - New order by: $newOrderBy",
    );

    state = state.copyWith(orderBy: newOrderBy);
    searchPonds();

    Logger.debug("[PondListLogic] - updateOrderBy", "END - Order by updated");
  }

  void updateStatus(int? newStatus) {
    Logger.debug(
      "[PondListLogic] - updateStatus",
      "START - New status: $newStatus",
    );

    state = state.copyWith(status: newStatus);
    searchPonds();

    Logger.debug("[PondListLogic] - updateStatus", "END - Status updated");
  }

  void updateProvinceFilter(int? newProvinceFilter) {
    Logger.debug(
      "[PondListLogic] - updateProvinceFilter",
      "START - New province filter: $newProvinceFilter",
    );

    state = state.copyWith(provinceFilter: newProvinceFilter);

    Logger.debug(
      "[PondListLogic] - updateProvinceFilter",
      "END - Province filter updated",
    );
  }

  void updateCityFilter(int? newCityFilter) {
    Logger.debug(
      "[PondListLogic] - updateCityFilter",
      "START - New city filter: $newCityFilter",
    );

    state = state.copyWith(cityFilter: newCityFilter);
    searchPonds();

    Logger.debug(
      "[PondListLogic] - updateCityFilter",
      "END - City filter updated",
    );
  }

  void updateFilter(String newFilter) {
    Logger.debug(
      "[PondListLogic] - updateFilter",
      "START - New filter: '$newFilter'",
    );

    state = state.copyWith(filter: newFilter);

    Logger.debug("[PondListLogic] - updateFilter", "END - Filter updated");
  }

  void resetScroll() {
    Logger.debug(
      "[PondListLogic] - resetScroll",
      "START - Resetting scroll state",
    );

    state = state.copyWith(
      ponds: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    safeNotifyListeners();

    Logger.debug("[PondListLogic] - resetScroll", "END - Scroll state reset");
  }

  void toPondDetail(int pondId) {
    Logger.debug("[PondListLogic] - toPondDetail", "START - Pond ID: $pondId");

    final appRouter = AppRouter(isAuthenticated: true);
    appRouter.router.push("/pond-detail/$pondId");

    Logger.debug(
      "[PondListLogic] - toPondDetail",
      "END - Navigation initiated",
    );
  }

  /// =================== API / Repository ===================
  Future<int> _getOrganizationId() async {
    Logger.debug(
      "[PondListLogic] - _getOrganizationId",
      "START - Getting organization ID",
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataRaw = prefs.getString("user_data");

      if (userDataRaw != null) {
        final userData = jsonDecode(userDataRaw);
        final orgId = int.tryParse(userData['organization_id'].toString()) ?? 0;

        Logger.debug(
          "[PondListLogic] - _getOrganizationId",
          "Organization ID found: $orgId",
        );
        Logger.debug("[PondListLogic] - _getOrganizationId", "END");
        return orgId;
      }

      Logger.warning(
        "[PondListLogic] - _getOrganizationId",
        "No user data found in SharedPreferences",
      );
      Logger.debug("[PondListLogic] - _getOrganizationId", "END");
      return 0;
    } catch (e, stackTrace) {
      Logger.error(
        "[PondListLogic] - _getOrganizationId",
        "Error getting organization ID: $e\n$stackTrace",
      );
      Logger.debug("[PondListLogic] - _getOrganizationId", "END");
      return 0;
    }
  }

  /// =================== Pond List ===================
  /// Reset & search ponds
  void searchPonds([BuildContext? context]) {
    Logger.debug(
      "[PondListLogic] - searchPonds",
      "START - Context provided: ${context != null}",
    );

    resetScroll();
    if (context != null) {
      loadMorePonds(context);
    }

    Logger.debug("[PondListLogic] - searchPonds", "END");
  }

  /// Load lebih banyak pond (pagination)
  Future<void> loadMorePonds(BuildContext context) async {
    Logger.debug("[PondListLogic] - loadMorePonds", "START");

    if (state.isFetchingPonds) {
      Logger.debug(
        "[PondListLogic] - loadMorePonds",
        "Already fetching ponds, skipping",
      );
      return;
    }

    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages) {
      Logger.debug(
        "[PondListLogic] - loadMorePonds",
        "All pages loaded (${state.lastFetchedPage}/$state.totalPages), skipping",
      );
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    Logger.debug("[PondListLogic] - loadMorePonds", "Loading page: $nextPage");

    final success = await getPondList(nextPage, context);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage, currentPage: nextPage);
      safeNotifyListeners();
      Logger.debug(
        "[PondListLogic] - loadMorePonds",
        "Successfully loaded page $nextPage",
      );
    } else {
      Logger.warning(
        "[PondListLogic] - loadMorePonds",
        "Failed to load page $nextPage",
      );
    }

    Logger.debug("[PondListLogic] - loadMorePonds", "END");
  }

  /// =================== API Fetch Function ===================
  Future<bool> getPondList(int pageNumber, BuildContext context) async {
    Logger.debug(
      "[PondListLogic] - getPondList",
      "==========================================",
    );
    Logger.debug(
      "[PondListLogic] - getPondList",
      "START - Page: $pageNumber, PageSize: ${state.pageSize}",
    );
    Logger.debug(
      "[PondListLogic] - getPondList",
      "Filters - OrderBy: ${state.orderBy}, SortType: ${state.sortType}",
    );
    Logger.debug(
      "[PondListLogic] - getPondList",
      "Filters - Status: ${state.status}, City: ${state.cityFilter}",
    );
    Logger.debug(
      "[PondListLogic] - getPondList",
      "Filters - Province: ${state.provinceFilter}, Filter: '${state.filter}'",
    );

    state = state.copyWith(isFetchingPonds: true);
    safeNotifyListeners();
    Logger.debug("[PondListLogic] - getPondList", "Set isFetchingPonds = true");

    try {
      Logger.debug("[PondListLogic] - getPondList", "Getting organization ID");
      final orgId = await _getOrganizationId();

      if (orgId <= 0) {
        Logger.error(
          "[PondListLogic] - getPondList",
          "Invalid OrganizationId: $orgId",
        );
        ShowPopup(
          context,
          status: "error",
          title: "Gagal Memuat Data",
          message: "Organisasi ID tidak valid",
          caller: "getPondList",
        );
        Logger.debug(
          "[PondListLogic] - getPondList",
          "END - Invalid organization ID",
        );
        Logger.debug(
          "[PondListLogic] - getPondList",
          "==========================================",
        );
        return false;
      }

      Logger.debug(
        "[PondListLogic] - getPondList",
        "Calling repository with Organization ID: $orgId",
      );
      final response = await repo.getPondList(
        organizationId: orgId,
        pageNumber: pageNumber,
        pageSize: state.pageSize,
        filter: state.filter,
        orderBy: state.orderBy,
        st: state.status,
        sortType: state.sortType,
        cityId: state.cityFilter,
      );

      Logger.debug(
        "[PondListLogic] - getPondList",
        "Repository response received",
      );
      Logger.debug("[PondListLogic] - getPondList", "Raw response: $response");

      final payload = response["payload"];
      final errorCode = response["error_code"];

      if (errorCode != "000000") {
        Logger.error(
          "[PondListLogic] - getPondList",
          "API Error - Code: $errorCode, Message: ${response["error_message"]}",
        );
        ShowPopup(
          context,
          status: "error",
          title: "Gagal Memuat Data",
          message: "Terjadi kesalahan saat mengambil daftar kolam",
          caller: "getPondList",
        );
        Logger.debug("[PondListLogic] - getPondList", "END - API error");
        Logger.debug(
          "[PondListLogic] - getPondList",
          "==========================================",
        );
        return false;
      }

      Logger.debug("[PondListLogic] - getPondList", "Processing payload");
      final newPondsJson = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );

      Logger.debug(
        "[PondListLogic] - getPondList",
        "Raw ponds list count: ${newPondsJson.length}",
      );

      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();
      Logger.debug(
        "[PondListLogic] - getPondList",
        "Parsed ${newPonds.length} pond models",
      );

      // Gabungkan dengan state lama tanpa duplikasi
      final allPonds = [...state.ponds, ...newPonds];
      final totalData = payload['total_data'] ?? state.totalData;
      final totalPages = (totalData / state.pageSize).ceil();

      Logger.debug(
        "[PondListLogic] - getPondList",
        "Total data: $totalData, Total pages: $totalPages",
      );
      Logger.debug(
        "[PondListLogic] - getPondList",
        "Combined ponds count: ${allPonds.length}",
      );

      state = state.copyWith(
        ponds: allPonds,
        totalData: totalData,
        totalPages: totalPages,
      );

      Logger.info(
        "[PondListLogic] - getPondList",
        "Successfully fetched ${newPonds.length} ponds, Total: ${allPonds.length}",
      );

      Logger.debug("[PondListLogic] - getPondList", "END - Success");
      Logger.debug(
        "[PondListLogic] - getPondList",
        "==========================================",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error("[PondListLogic] - getPondList", "Exception: $e");
      Logger.error("[PondListLogic] - getPondList", "Stack trace: $stackTrace");

      ShowPopup(
        context,
        status: "error",
        title: "Gagal Memuat Data",
        message: "Terjadi kesalahan saat mengambil daftar data kolam",
        caller: "getPondList",
      );

      Logger.debug("[PondListLogic] - getPondList", "END - Exception");
      Logger.debug(
        "[PondListLogic] - getPondList",
        "==========================================",
      );
      return false;
    } finally {
      state = state.copyWith(isFetchingPonds: false);
      safeNotifyListeners();
      Logger.debug(
        "[PondListLogic] - getPondList",
        "Set isFetchingPonds = false",
      );
    }
  }

  /// =================== Polling ===================
  Future<void> _refreshPondList() async {
    Logger.debug(
      "[PondListLogic] - _refreshPondList",
      "START - Refreshing pond list",
    );

    searchPonds();

    Logger.debug(
      "[PondListLogic] - _refreshPondList",
      "END - Refresh completed",
    );
  }

  void _startPollingPondList() {
    Logger.debug(
      "[PondListLogic] - _startPollingPondList",
      "START - Starting polling",
    );

    _pollingTimer?.cancel();
    Logger.debug(
      "[PondListLogic] - _startPollingPondList",
      "Previous timer cancelled",
    );

    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      Logger.debug("[PondListLogic] - _pollingTimer", "Polling triggered");
      await _refreshPondList();
    });

    Logger.debug(
      "[PondListLogic] - _startPollingPondList",
      "New timer started with 30 seconds interval",
    );
    Logger.debug(
      "[PondListLogic] - _startPollingPondList",
      "END - Polling started",
    );
  }
}
