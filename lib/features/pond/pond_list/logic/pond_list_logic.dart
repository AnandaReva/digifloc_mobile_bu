import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/features/pond/pond_list/models/pond_list_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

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
      Logger.error("safeNotifyListeners", "Error: $e\n$stackTrace");
    }
  }

  /// =================== Public Interface ===================
  void init() async {
    Logger.debug("PondListPageLogic - init", "Initializing logic...");
    await _getAvailableProvinceList();
    searchPonds();
    _startPollingPondList();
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
    Logger.debug("[PondListLogic] - toPondDetail - currpondId: ", pondId);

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

  Future<bool> _getAvailableProvinceList() async {
    final orgId = await _getOrganizationId();
    if (orgId <= 0) return false;

    state = state.copyWith(isFetchingAvailableProvinces: true);
    safeNotifyListeners();

    try {
      final response = await repo.getAvailableProvinceList(orgId);
      final payload = response['payload'];

      if (payload?["status"] != "success") return false;

      state = state.copyWith(
        availableProvinces: List<Map<String, dynamic>>.from(
          payload['province_list'],
        ),
      );

      return true;
    } catch (e) {
      Logger.error("_getAvailableProvinceList", e.toString());
      return false;
    } finally {
      state = state.copyWith(isFetchingAvailableProvinces: false);
      safeNotifyListeners();
    }
  }

  Future<bool> _getAvailableCityList() async {
    final orgId = await _getOrganizationId();
    if (orgId <= 0 || state.provinceFilter == null) return false;

    state = state.copyWith(isFetchingAvailableCities: true);
    safeNotifyListeners();

    try {
      final response = await repo.getAvailableCityList(
        organizationId: orgId,
        provinceId: state.provinceFilter!,
      );
      final payload = response['payload'];
      if (payload?["status"] != "success") return false;

      state = state.copyWith(
        availableCities: List<Map<String, dynamic>>.from(payload['city_list']),
      );
      return true;
    } catch (e) {
      Logger.error("_getAvailableCityList", e.toString());
      return false;
    } finally {
      state = state.copyWith(isFetchingAvailableCities: false);
      safeNotifyListeners();
    }
  }

  /// =================== Pond List ===================
  void searchPonds() {
    resetScroll();
    loadMorePonds();
  }

  Future<void> loadMorePonds() async {
    if (state.isFetchingPonds) return;
    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages)
      return;

    final nextPage = state.lastFetchedPage + 1;
    final orgId = await _getOrganizationId();
    if (orgId <= 0) return;

    state = state.copyWith(isFetchingPonds: true);
    safeNotifyListeners();

    try {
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
      if (payload?["status"] != "success") return;

      final newPonds = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );
      final allPonds = List<Map<String, dynamic>>.from(state.ponds)
        ..addAll(newPonds);

      final totalData = payload['total_data'] ?? state.totalData;
      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        ponds: allPonds,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: nextPage,
        lastFetchedPage: nextPage,
      );
    } catch (e) {
      Logger.error("_getPondList", e.toString());
    } finally {
      state = state.copyWith(isFetchingPonds: false);
      safeNotifyListeners();
    }
  }

  /// =================== Polling ===================
  void _startPollingPondList() {
    _pollingTimer?.cancel();

    _pollingTimer = Timer.periodic(
      const Duration(seconds: 30), // sesuaikan interval
      (_) async => _refreshPondList(),
    );
  }

  Future<void> _refreshPondList() async {
    searchPonds();
  }
}
