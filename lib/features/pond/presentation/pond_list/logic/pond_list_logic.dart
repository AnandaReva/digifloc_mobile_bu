import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_list_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:go_router/go_router.dart';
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
  void init(BuildContext context) async {
    Logger.debug(
      "[PondListLogic] - init",
      "==========================================",
    );
    Logger.debug(
      "[PondListLogic] - init",
      "START - Initializing PondListLogic",
    );

    //  searchPonds();

    getPondList(1, context);

    await Future.delayed(const Duration(seconds: 10));

    _startPollingPondList(context); // Pass the context to start polling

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

  void toPondDetail(BuildContext context, int pondId) {
     Logger.debug("[PondListLogic] - toPondDetail", "pondId: , $pondId");
    final pond = state.ponds.firstWhere((p) => p.id == pondId);

    final currPondData = Uri.encodeComponent(jsonEncode(pond.toJson()));

    context.push("/pond-detail?currPondData=$currPondData");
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
    Logger.info(
      "[PondListLogic] - getPondList",
      "called with page=$pageNumber",
    );

    state = state.copyWith(isFetchingPonds: true);
    safeNotifyListeners();
    Logger.debug("[PondListLogic] - getPondList", "Set isFetchingPonds = true");

    try {
      final orgId = await _getOrganizationId();

      if (orgId <= 0) {
        Logger.error(
          "[PondListLogic] - getPondList",
          "Invalid organizationId=$orgId",
        );
        ShowPopup(
          context,
          status: "error",
          title: "Gagal Memuat Data",
          message: "Organisasi ID tidak valid",
          caller: "getPondList",
        );
        return false;
      }

      Logger.debug(
        "[PondListLogic] - getPondList",
        "Fetching ponds from repo...",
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

      final errorCode = response["error_code"]?.toString();
      final payload = response["payload"] ?? {};

      Logger.debug(
        "[PondListLogic] - getPondList",
        "Repo response received: errorCode=$errorCode, payloadKeys=${payload.keys.toList()}",
      );

      if (errorCode != "000") {
        Logger.error(
          "[PondListLogic] - getPondList",
          "API error, code=$errorCode",
        );

        if (errorCode == "401") {
          ShowPopup(
            context,
            status: "error",
            title: "Gagal Memuat Data",
            message: "Sesi Anda sudah berakhir, silakan login kembali.",
            caller: "getPondList",
          );
        } else if (errorCode == "429") {
          final remaining = payload['remaining_time'] ?? 60;
          ShowPopup(
            context,
            status: "error",
            title: "Terlalu Banyak Permintaan",
            message: "Coba lagi dalam $remaining detik.",
            caller: "getPondList",
          );
        } else {
          ShowPopup(
            context,
            status: "error",
            title: "Gagal Memuat Data",
            message: "Terjadi kesalahan (kode: $errorCode)",
            caller: "getPondList",
          );
        }

        throw Exception("getPondList gagal dengan kode: $errorCode");
      }

      // ✅ sukses
      final newPondsJson = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );
      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();

      final allPonds = [...state.ponds, ...newPonds];
      final totalData = payload['total_data'] ?? state.totalData;
      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        ponds: allPonds,
        totalData: totalData,
        totalPages: totalPages,
      );

      Logger.info(
        "[PondListLogic] - getPondList",
        "Fetched ${newPonds.length} ponds, total=${allPonds.length}",
      );

      return true;
    } catch (e, st) {
      Logger.error("[PondListLogic] - getPondList", "Exception: $e");
      Logger.error("[PondListLogic] - getPondList", "StackTrace: $st");

      if (e is! Exception) {
        ShowPopup(
          context,
          status: "error",
          title: "Gagal Memuat Data",
          message: "Terjadi kesalahan saat mengambil daftar kolam",
          caller: "getPondList",
        );
      }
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
  /// 🔹 Fetch ulang halaman tertentu tanpa reset pagination
  Future<void> refreshCurrentPage(BuildContext context) async {
    Logger.debug(
      "[PondListLogic] - refreshCurrentPage",
      "START - Refreshing current page ${state.currentPage}",
    );

    final success = await getPondListPolling(state.currentPage, context);
    if (success) {
      Logger.debug(
        "[PondListLogic] - refreshCurrentPage",
        "Successfully refreshed page ${state.currentPage}",
      );
    } else {
      Logger.warning(
        "[PondListLogic] - refreshCurrentPage",
        "Failed to refresh page ${state.currentPage}",
      );
    }

    Logger.debug(
      "[PondListLogic] - refreshCurrentPage",
      "END - Refresh completed",
    );
  }

  void _startPollingPondList(BuildContext context) {
    Logger.debug(
      "[PondListLogic] - _startPollingPondList",
      "START - Starting polling",
    );

    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(AppConstants.pondListInterval, (_) async {
      Logger.debug("[PondListLogic] - _pollingTimer", "Polling triggered");
      await _refreshPondList(context);
    });

    Logger.debug(
      "[PondListLogic] - _startPollingPondList",
      "END - Polling started",
    );
  }

  Future<void> _refreshPondList(BuildContext context) async {
    Logger.debug(
      "[PondListLogic] - _refreshPondList",
      "START - Refreshing pond list (polling mode)",
    );

    await refreshCurrentPage(context);

    Logger.debug(
      "[PondListLogic] - _refreshPondList",
      "END - Refresh completed",
    );
  }

  /// 🔹 Mirip getPondList tapi replace data halaman saat ini
  Future<bool> getPondListPolling(int pageNumber, BuildContext context) async {
    Logger.info(
      "[PondListLogic] - getPondListPolling",
      "called with page=$pageNumber",
    );

    try {
      final orgId = await _getOrganizationId();
      if (orgId <= 0) return false;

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

      final payload = response["payload"] ?? {};
      final newPondsJson = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );
      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();

      // 🔥 Replace data di page sekarang, bukan append
      final updatedPonds = [...state.ponds];
      final startIndex = (pageNumber - 1) * state.pageSize;
      for (int i = 0; i < newPonds.length; i++) {
        if (startIndex + i < updatedPonds.length) {
          updatedPonds[startIndex + i] = newPonds[i];
        }
      }

      state = state.copyWith(
        ponds: updatedPonds,
        totalData: payload['total_data'] ?? state.totalData,
      );

      safeNotifyListeners();
      return true;
    } catch (e, st) {
      Logger.error("[PondListLogic] - getPondListPolling", "Exception: $e");
      Logger.error("[PondListLogic] - getPondListPolling", "StackTrace: $st");
      return false;
    }
  }
}
