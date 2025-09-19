import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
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
  BuildContext? _currentContext;

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void setContext(BuildContext context) {
    _currentContext = context;
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "[PondListLogic] - safeNotifyListeners",
        "Error notifying listeners: $e\n$stackTrace",
      );
    }
  }

  void init() async {
    if (_currentContext == null) return;
    getPondList(1);
    await Future.delayed(const Duration(seconds: 10));
    _startPollingPondList();
  }

  void showPopup({
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    if (_currentContext != null) {
      _currentContext!.read<PopupInfoLogic>().show(
            status: status,
            title: title,
            message: message,
          );
    }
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
    if (_currentContext == null) return;

    final pond = state.ponds.firstWhere((p) => p.id == pondId);
    final currPondData = Uri.encodeComponent(jsonEncode(pond.toJson()));
    _currentContext!.push("/pond-detail?currPondData=$currPondData");
  }

  Future<int> _getOrganizationId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataRaw = prefs.getString("user_data");
      if (userDataRaw != null) {
        final userData = jsonDecode(userDataRaw);
        final orgId = int.tryParse(userData['organization_id'].toString()) ?? 0;
        return orgId;
      }
      return 0;
    } catch (e, stackTrace) {
      Logger.error("[PondListLogic] - _getOrganizationId", e.toString());
      return 0;
    }
  }

  void searchPonds() {
    resetScroll();
    loadMorePonds();
  }

  Future<void> loadMorePonds() async {
    if (state.isFetchingPonds) return;
    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages) return;

    final nextPage = state.lastFetchedPage + 1;
    final success = await getPondList(nextPage);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage, currentPage: nextPage);
      safeNotifyListeners();
    }
  }

  Future<bool> getPondList(int pageNumber) async {
    state = state.copyWith(isFetchingPonds: true);
    safeNotifyListeners();

    try {
      final orgId = await _getOrganizationId();
      if (orgId <= 0) {
        showPopup(
          status: "error",
          title: "Gagal Memuat Data",
          message: "Organisasi ID tidak valid",
          caller: "getPondList",
        );
        return false;
      }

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

      if (errorCode != "000") {
        showPopup(
          status: "error",
          title: "Gagal Memuat Data",
          message: "Terjadi kesalahan (kode: $errorCode)",
          caller: "getPondList",
        );
        return false;
      }

      final newPondsJson = List<Map<String, dynamic>>.from(payload['pond_list'] ?? []);
      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();

      // ✅ Hanya append pond baru yang belum ada
      final existingIds = state.ponds.map((e) => e.id).toSet();
      final uniqueNewPonds = newPonds.where((p) => !existingIds.contains(p.id)).toList();
      final allPonds = [...state.ponds, ...uniqueNewPonds];

      final totalData = payload['total_data'] ?? state.totalData;
      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        ponds: allPonds,
        totalData: totalData,
        totalPages: totalPages,
      );

      return true;
    } catch (e, st) {
      Logger.error("[PondListLogic] - getPondList", "Exception: $e\n$st");
      return false;
    } finally {
      state = state.copyWith(isFetchingPonds: false);
      safeNotifyListeners();
    }
  }

  Future<void> refreshCurrentPage() async {
    await getPondListPolling(state.currentPage);
  }

  void _startPollingPondList() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(AppConstants.pondListInterval, (_) async {
      await _refreshPondList();
    });
  }

  Future<void> _refreshPondList() async {
    await refreshCurrentPage();
  }

  Future<bool> getPondListPolling(int pageNumber) async {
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
      final newPondsJson = List<Map<String, dynamic>>.from(payload['pond_list'] ?? []);
      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();

      // 🔹 Replace halaman sekarang
      final updatedPonds = [...state.ponds];
      final startIndex = (pageNumber - 1) * state.pageSize;

      for (int i = 0; i < newPonds.length; i++) {
        if (startIndex + i < updatedPonds.length) {
          updatedPonds[startIndex + i] = newPonds[i];
        } else {
          updatedPonds.add(newPonds[i]);
        }
      }

      state = state.copyWith(
        ponds: updatedPonds,
        totalData: payload['total_data'] ?? state.totalData,
      );

      safeNotifyListeners();
      return true;
    } catch (e, st) {
      Logger.error("[PondListLogic] - getPondListPolling", "Exception: $e\n$st");
      return false;
    }
  }
}
