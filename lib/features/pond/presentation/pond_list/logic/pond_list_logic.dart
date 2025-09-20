import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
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
  final className = "[PondList]";
  final repo = PondRepository(ApiMainService());

  PondListModel state = PondListModel();

  Timer? _pollingTimer;
  BuildContext? _currentContext;
  bool _isInitialized = false;

  @override
  void dispose() {
    Logger.info("$className - dispose", "Memulai dispose PondListLogic");
    _pollingTimer?.cancel();
    Logger.info("$className - dispose", "Polling timer dibatalkan");
    super.dispose();
    Logger.info("$className - dispose", "Dispose selesai");
  }

  void setContext(BuildContext context) {
    Logger.info("$className - setContext", "Mengatur context: $context");
    _currentContext = context;
    Logger.info("$className - setContext", "Context berhasil diatur");
  }

  void safeNotifyListeners() {
    Logger.info(
      "$className - safeNotifyListeners",
      "Memanggil safeNotifyListeners",
    );
    try {
      Logger.info(
        "$className - safeNotifyListeners",
        "Mencoba memanggil notifyListeners",
      );
      notifyListeners();
      Logger.info(
        "$className - safeNotifyListeners",
        "notifyListeners berhasil dipanggil",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className -  safeNotifyListeners",
        "Error notifying listeners: $e\n$stackTrace",
      );
    }
  }

  Future<void> init() async {
    if (_isInitialized) {
      Logger.info("$className - init", "Sudah diinisialisasi, skip");
      return;
    }
    _isInitialized = true; // ✅ tandai sudah jalan

    Logger.info("$className - init", "Memulai inisialisasi PondListLogic");
    if (_currentContext == null) {
      Logger.warning(
        "$className - init",
        "Context belum diatur, init dibatalkan",
      );
      return;
    }

    Logger.info("$className - init", "Memanggil getPondList dengan page 1");
    await getPondList(1);

    Logger.info(
      "$className - init",
      "Menunggu 10 detik sebelum memulai polling",
    );
    await Future.delayed(const Duration(seconds: 10));

    Logger.info("$className - init", "Memulai polling pond list");
    _startPollingPondList();
    Logger.info("$className - init", "Inisialisasi selesai");
  }

  // === POPUP INFO ===
  void showPopup({
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    Logger.info(
      "$className - showPopup",
      "Memanggil showPopup dari caller: $caller",
    );
    Logger.debug(
      "$className - showPopup",
      "Status: $status, Title: $title, Message: $message",
    );

    if (_currentContext != null) {
      Logger.info(
        "$className - showPopup",
        "Context tersedia, menampilkan popup",
      );
      _currentContext!.read<PopupInfoLogic>().show(
        status: status,
        title: title,
        message: message,
      );
      Logger.info("$className - showPopup", "Popup berhasil ditampilkan");
    } else {
      Logger.warning(
        "$className - showPopup",
        "Context tidak tersedia, popup tidak dapat ditampilkan",
      );
    }
  }

  // === POPUP CONFIRM ===
  void showConfirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    required String confirmText,
    VoidCallback? onCancel,
  }) {
    Logger.info("$className - showConfirm", "Memanggil showConfirm");
    Logger.debug(
      "$className - showConfirm",
      "Title: $title, Message: $message, ConfirmText: $confirmText",
    );

    if (_currentContext != null) {
      Logger.info(
        "$className - showConfirm",
        "Context tersedia, menampilkan popup konfirmasi",
      );
      _currentContext!.read<PopupConfirmLogic>().show(
        title: title,
        message: message,
        onConfirm: onConfirm,
        confirmText: confirmText,
        onCancel: onCancel,
      );
      Logger.info(
        "$className - showConfirm",
        "Popup konfirmasi berhasil ditampilkan",
      );
    } else {
      Logger.warning(
        "$className - showConfirm",
        "Context tidak tersedia, popup konfirmasi tidak dapat ditampilkan",
      );
    }
  }

  // === LOADING SPINNER ===
  void showLoading() {
    Logger.info("$className - showLoading", "Menampilkan loading spinner");
    LoadingSpinnerLogic.show();
    Logger.info("$className - showLoading", "Loading spinner ditampilkan");
  }

  void hideLoading() {
    Logger.info("$className - hideLoading", "Menyembunyikan loading spinner");
    LoadingSpinnerLogic.hide();
    Logger.info("$className - hideLoading", "Loading spinner disembunyikan");
  }

  void updateSortType(String newSortType) {
    Logger.info(
      "$className - updateSortType",
      "Memperbarui sortType: $newSortType",
    );
    Logger.debug(
      "$className - updateSortType",
      "SortType sebelumnya: ${state.sortType}",
    );

    state = state.copyWith(sortType: newSortType);
    Logger.info(
      "$className - updateSortType",
      "SortType diperbarui: ${state.sortType}",
    );

    safeNotifyListeners();
    Logger.info(
      "$className - updateSortType",
      "Memanggil searchPonds setelah update sortType",
    );
    searchPonds();
  }

  void updateOrderBy(String newOrderBy) {
    Logger.info(
      "$className - updateOrderBy",
      "Memperbarui orderBy: $newOrderBy",
    );
    Logger.debug(
      "$className - updateOrderBy",
      "OrderBy sebelumnya: ${state.orderBy}",
    );

    state = state.copyWith(orderBy: newOrderBy);
    Logger.info(
      "$className - updateOrderBy",
      "OrderBy diperbarui: ${state.orderBy}",
    );

    Logger.info(
      "$className - updateOrderBy",
      "Memanggil searchPonds setelah update orderBy",
    );
    searchPonds();
  }

  void updateStatus(int? newStatus) {
    Logger.info("$className - updateStatus", "Memperbarui status: $newStatus");
    Logger.debug(
      "$className - updateStatus",
      "Status sebelumnya: ${state.status}",
    );

    state = state.copyWith(status: newStatus);
    Logger.info(
      "$className - updateStatus",
      "Status diperbarui: ${state.status}",
    );

    Logger.info(
      "$className - updateStatus",
      "Memanggil searchPonds setelah update status",
    );
    searchPonds();
  }

  void updateProvinceFilter(int? newProvinceFilter) {
    Logger.info(
      "$className - updateProvinceFilter",
      "Memperbarui provinceFilter: $newProvinceFilter",
    );
    Logger.debug(
      "$className - updateProvinceFilter",
      "ProvinceFilter sebelumnya: ${state.provinceFilter}",
    );

    state = state.copyWith(provinceFilter: newProvinceFilter);
    Logger.info(
      "$className - updateProvinceFilter",
      "ProvinceFilter diperbarui: ${state.provinceFilter}",
    );
  }

  void updateCityFilter(int? newCityFilter) {
    Logger.info(
      "$className - updateCityFilter",
      "Memperbarui cityFilter: $newCityFilter",
    );
    Logger.debug(
      "$className - updateCityFilter",
      "CityFilter sebelumnya: ${state.cityFilter}",
    );

    state = state.copyWith(cityFilter: newCityFilter);
    Logger.info(
      "$className - updateCityFilter",
      "CityFilter diperbarui: ${state.cityFilter}",
    );

    Logger.info(
      "$className - updateCityFilter",
      "Memanggil searchPonds setelah update cityFilter",
    );
    searchPonds();
  }

  void updateFilter(String newFilter) {
    Logger.info("$className - updateFilter", "Memperbarui filter: $newFilter");
    Logger.debug(
      "$className - updateFilter",
      "Filter sebelumnya: ${state.filter}",
    );

    state = state.copyWith(filter: newFilter);
    Logger.info(
      "$className - updateFilter",
      "Filter diperbarui: ${state.filter}",
    );
  }

  void resetScroll() {
    Logger.info("$className - resetScroll", "Merreset scroll state");
    Logger.debug(
      "$className - resetScroll",
      "State sebelum reset: ponds=${state.ponds.length}, lastFetchedPage=${state.lastFetchedPage}, currentPage=${state.currentPage}, totalPages=${state.totalPages}",
    );

    state = state.copyWith(
      ponds: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );

    Logger.debug(
      "$className - resetScroll",
      "State setelah reset: ponds=${state.ponds.length}, lastFetchedPage=${state.lastFetchedPage}, currentPage=${state.currentPage}, totalPages=${state.totalPages}",
    );

    safeNotifyListeners();
    Logger.info("$className - resetScroll", "Reset scroll selesai");
  }

  void toPondDetail(int pondId) {
    Logger.info(
      "$className - toPondDetail",
      "Navigasi ke detail pond dengan ID: $pondId",
    );

    if (_currentContext == null) {
      Logger.warning(
        "$className - toPondDetail",
        "Context tidak tersedia, navigasi dibatalkan",
      );
      return;
    }

    try {
      Logger.info(
        "$className - toPondDetail",
        "Mencari pond dengan ID: $pondId",
      );
      final pond = state.ponds.firstWhere((p) => p.id == pondId);
      Logger.info("$className - toPondDetail", "Pond ditemukan: ${pond.name}");

      Logger.info("$className - toPondDetail", "Mengencode data pond ke JSON");
      final currPondData = Uri.encodeComponent(jsonEncode(pond.toJson()));
      Logger.info("$className - toPondDetail", "Data pond berhasil diencode");

      Logger.info(
        "$className - toPondDetail",
        "Navigasi ke halaman pond-detail",
      );
      _currentContext!.push("/pond-detail?currPondData=$currPondData");
      Logger.info("$className - toPondDetail", "Navigasi berhasil");
    } catch (e) {
      Logger.error(
        "$className - toPondDetail",
        "Error saat navigasi ke detail pond: $e",
      );
    }
  }

  Future<int> _getOrganizationId() async {
    Logger.info(
      "$className - _getOrganizationId",
      "Mendapatkan organization ID",
    );

    try {
      Logger.info(
        "$className - _getOrganizationId",
        "Mengakses SharedPreferences",
      );
      final prefs = await SharedPreferences.getInstance();

      Logger.info(
        "$className - _getOrganizationId",
        "Mengambil user_data dari SharedPreferences",
      );
      final userDataRaw = prefs.getString("user_data");

      if (userDataRaw != null) {
        Logger.info(
          "$className - _getOrganizationId",
          "User data ditemukan, mendecode JSON",
        );
        final userData = jsonDecode(userDataRaw);

        Logger.info(
          "$className - _getOrganizationId",
          "Mengambil organization_id dari user data",
        );
        final orgId = int.tryParse(userData['organization_id'].toString()) ?? 0;
        Logger.info(
          "$className - _getOrganizationId",
          "Organization ID: $orgId",
        );

        return orgId;
      } else {
        Logger.warning(
          "$className - _getOrganizationId",
          "User data tidak ditemukan di SharedPreferences",
        );
        return 0;
      }
    } catch (e) {
      Logger.error(
        "$className - _getOrganizationId",
        "Error mendapatkan organization ID: $e",
      );
      return 0;
    }
  }

  void searchPonds() {
    Logger.info("$className - searchPonds", "Memulai pencarian ponds");

    Logger.info("$className - searchPonds", "Memanggil resetScroll");
    resetScroll();

    Logger.info("$className - searchPonds", "Memanggil loadMorePonds");
    loadMorePonds();

    Logger.info("$className - searchPonds", "Pencarian ponds dimulai");
  }

  Future<void> loadMorePonds() async {
    Logger.info("$className - loadMorePonds", "Memuat lebih banyak ponds");

    if (state.isFetchingPonds) {
      Logger.warning(
        "$className - loadMorePonds",
        "Sedang fetching ponds, proses dibatalkan",
      );
      return;
    }

    if (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages) {
      Logger.info(
        "$className - loadMorePonds",
        "Semua halaman sudah diambil, proses dibatalkan",
      );
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    Logger.info("$className - loadMorePonds", "Halaman berikutnya: $nextPage");

    Logger.info(
      "$className - loadMorePonds",
      "Memanggil getPondList untuk halaman $nextPage",
    );
    final success = await getPondList(nextPage);

    if (success) {
      Logger.info(
        "$className - loadMorePonds",
        "getPondList berhasil untuk halaman $nextPage",
      );
      Logger.debug(
        "$className - loadMorePonds",
        "State sebelum update: lastFetchedPage=${state.lastFetchedPage}, currentPage=${state.currentPage}",
      );

      state = state.copyWith(lastFetchedPage: nextPage, currentPage: nextPage);

      Logger.debug(
        "$className - loadMorePonds",
        "State setelah update: lastFetchedPage=${state.lastFetchedPage}, currentPage=${state.currentPage}",
      );

      safeNotifyListeners();
      Logger.info("$className - loadMorePonds", "Listener diberi notifikasi");
    } else {
      Logger.warning(
        "$className - loadMorePonds",
        "getPondList gagal untuk halaman $nextPage",
      );
    }

    Logger.info("$className - loadMorePonds", "Proses loadMorePonds selesai");
  }

  Future<bool> getPondList(int pageNumber) async {
    Logger.info(
      "$className - getPondList",
      "Memulai getPondList untuk halaman: $pageNumber",
    );

    showLoading();
    Logger.info("$className - getPondList", "Loading spinner ditampilkan");

    state = state.copyWith(isFetchingPonds: true);
    Logger.info("$className - getPondList", "isFetchingPonds diatur ke true");

    safeNotifyListeners();
    Logger.info(
      "$className - getPondList",
      "Listener diberi notifikasi setelah update isFetchingPonds",
    );

    try {
      Logger.info("$className - getPondList", "Mendapatkan organization ID");
      final orgId = await _getOrganizationId();
      Logger.info("$className - getPondList", "Organization ID: $orgId");

      if (orgId <= 0) {
        Logger.warning(
          "$className - getPondList",
          "Organization ID tidak valid: $orgId",
        );
        showPopup(
          status: "error",
          title: "Gagal Memuat Data",
          message: "Organisasi ID tidak valid",
          caller: "getPondList",
        );
        return false;
      }

      Logger.info(
        "$className - getPondList",
        "Memanggil repo.getPondList dengan parameter:",
      );
      Logger.debug(
        "$className - getPondList",
        "organizationId: $orgId, pageNumber: $pageNumber, pageSize: ${state.pageSize}, filter: ${state.filter}, orderBy: ${state.orderBy}, st: ${state.status}, sortType: ${state.sortType}, cityId: ${state.cityFilter}",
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

      Logger.info(
        "$className - getPondList",
        "Response diterima dari repo.getPondList",
      );
      Logger.debug("$className - getPondList", "Response: $response");

      final errorCode = response["error_code"]?.toString();
      final payload = response["payload"] ?? {};

      Logger.info("$className - getPondList", "Error code: $errorCode");
      Logger.debug("$className - getPondList", "Payload: $payload");

      if (errorCode != "000") {
        Logger.warning(
          "$className - getPondList",
          "Error code tidak 000: $errorCode",
        );
        showPopup(
          status: "error",
          title: "Gagal Memuat Data",
          message: "Terjadi kesalahan (kode: $errorCode)",
          caller: "getPondList",
        );
        return false;
      }

      Logger.info(
        "$className - getPondList",
        "Mengambil pond_list dari payload",
      );
      final newPondsJson = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );
      Logger.info(
        "$className - getPondList",
        "Jumlah pond baru: ${newPondsJson.length}",
      );

      Logger.info("$className - getPondList", "Mengkonversi JSON ke PondModel");
      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();
      Logger.info("$className - getPondList", "Konversi selesai");

      // ✅ Hanya append pond baru yang belum ada
      Logger.info(
        "$className - getPondList",
        "Memfilter pond baru yang belum ada",
      );
      final existingIds = state.ponds.map((e) => e.id).toSet();
      Logger.info(
        "$className - getPondList",
        "Jumlah pond existing: ${existingIds.length}",
      );

      final uniqueNewPonds = newPonds
          .where((p) => !existingIds.contains(p.id))
          .toList();
      Logger.info(
        "$className - getPondList",
        "Jumlah pond unik baru: ${uniqueNewPonds.length}",
      );

      final allPonds = [...state.ponds, ...uniqueNewPonds];
      Logger.info(
        "$className - getPondList",
        "Total semua pond: ${allPonds.length}",
      );

      final totalData = payload['total_data'] ?? state.totalData;
      final totalPages = (totalData / state.pageSize).ceil();

      Logger.info("$className - getPondList", "Total data: $totalData");
      Logger.info("$className - getPondList", "Total pages: $totalPages");

      Logger.info(
        "$className - getPondList",
        "Memperbarui state dengan data baru",
      );
      Logger.debug(
        "$className - getPondList",
        "State sebelum update: ponds=${state.ponds.length}, totalData=${state.totalData}, totalPages=${state.totalPages}",
      );

      state = state.copyWith(
        ponds: allPonds,
        totalData: totalData,
        totalPages: totalPages,
      );

      Logger.debug(
        "$className - getPondList",
        "State setelah update: ponds=${state.ponds.length}, totalData=${state.totalData}, totalPages=${state.totalPages}",
      );

      Logger.info(
        "$className - getPondList",
        "getPondList berhasil untuk halaman $pageNumber",
      );
      return true;
    } catch (e, st) {
      Logger.error("$className -  getPondList", "Exception: $e\n$st");
      return false;
    } finally {
      Logger.info("$className - getPondList", "Memasuki blok finally");

      hideLoading();
      Logger.info("$className - getPondList", "Loading spinner disembunyikan");

      state = state.copyWith(isFetchingPonds: false);
      Logger.info(
        "$className - getPondList",
        "isFetchingPonds diatur ke false",
      );

      safeNotifyListeners();
      Logger.info(
        "$className - getPondList",
        "Listener diberi notifikasi setelah update state",
      );

      Logger.info(
        "$className - getPondList",
        "getPondList selesai untuk halaman $pageNumber",
      );
    }
  }

  Future<void> refreshCurrentPage() async {
    Logger.info(
      "$className - refreshCurrentPage",
      "Memulai refresh halaman saat ini: ${state.currentPage}",
    );

    await getPondListPolling(state.currentPage);
    Logger.info("$className - refreshCurrentPage", "Refresh halaman selesai");
  }

  void _startPollingPondList() {
    Logger.info(
      "$className - _startPollingPondList",
      "Memulai polling pond list",
    );

    _pollingTimer?.cancel();
    Logger.info(
      "$className - _startPollingPondList",
      "Timer sebelumnya dibatalkan",
    );

    Logger.info(
      "$className - _startPollingPondList",
      "Membuat timer baru dengan interval: ${AppConstants.pondListInterval}",
    );
    _pollingTimer = Timer.periodic(AppConstants.pondListInterval, (_) async {
      Logger.info(
        "$className - _startPollingPondList",
        "Timer triggered, memanggil _refreshPondList",
      );
      await _refreshPondList();
    });

    Logger.info(
      "$className - _startPollingPondList",
      "Polling timer berhasil dimulai",
    );
  }

  Future<void> _refreshPondList() async {
    Logger.info("$className - _refreshPondList", "Memulai refresh pond list");

    await refreshCurrentPage();
    Logger.info("$className - _refreshPondList", "Refresh pond list selesai");
  }

  Future<bool> getPondListPolling(int pageNumber) async {
    Logger.info(
      "$className - getPondListPolling",
      "Memulai getPondListPolling untuk halaman: $pageNumber",
    );

    try {
      Logger.info(
        "$className - getPondListPolling",
        "Mendapatkan organization ID",
      );
      final orgId = await _getOrganizationId();
      Logger.info("$className - getPondListPolling", "Organization ID: $orgId");

      if (orgId <= 0) {
        Logger.warning(
          "$className - getPondListPolling",
          "Organization ID tidak valid: $orgId",
        );
        return false;
      }

      Logger.info(
        "$className - getPondListPolling",
        "Memanggil repo.getPondList dengan parameter:",
      );
      Logger.debug(
        "$className - getPondListPolling",
        "organizationId: $orgId, pageNumber: $pageNumber, pageSize: ${state.pageSize}, filter: ${state.filter}, orderBy: ${state.orderBy}, st: ${state.status}, sortType: ${state.sortType}, cityId: ${state.cityFilter}",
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

      Logger.info(
        "$className - getPondListPolling",
        "Response diterima dari repo.getPondList",
      );
      Logger.debug("$className - getPondListPolling", "Response: $response");

      final payload = response["payload"] ?? {};

      Logger.info(
        "$className - getPondListPolling",
        "Mengambil pond_list dari payload",
      );
      final newPondsJson = List<Map<String, dynamic>>.from(
        payload['pond_list'] ?? [],
      );
      Logger.info(
        "$className - getPondListPolling",
        "Jumlah pond baru: ${newPondsJson.length}",
      );

      Logger.info(
        "$className - getPondListPolling",
        "Mengkonversi JSON ke PondModel",
      );
      final newPonds = newPondsJson.map((e) => PondModel.fromJson(e)).toList();
      Logger.info("$className - getPondListPolling", "Konversi selesai");

      // 🔹 Replace halaman sekarang
      Logger.info(
        "$className - getPondListPolling",
        "Mengganti pond pada halaman saat ini",
      );
      final updatedPonds = [...state.ponds];
      Logger.info(
        "$className - getPondListPolling",
        "Jumlah pond sebelum update: ${updatedPonds.length}",
      );

      final startIndex = (pageNumber - 1) * state.pageSize;
      Logger.info(
        "$className - getPondListPolling",
        "Start index untuk update: $startIndex",
      );

      for (int i = 0; i < newPonds.length; i++) {
        if (startIndex + i < updatedPonds.length) {
          Logger.debug(
            "$className - getPondListPolling",
            "Mengganti pond pada index: ${startIndex + i}",
          );
          updatedPonds[startIndex + i] = newPonds[i];
        } else {
          Logger.debug(
            "$className - getPondListPolling",
            "Menambahkan pond baru pada index: ${updatedPonds.length}",
          );
          updatedPonds.add(newPonds[i]);
        }
      }

      Logger.info(
        "$className - getPondListPolling",
        "Jumlah pond setelah update: ${updatedPonds.length}",
      );

      final totalData = payload['total_data'] ?? state.totalData;
      Logger.info("$className - getPondListPolling", "Total data: $totalData");

      Logger.info(
        "$className - getPondListPolling",
        "Memperbarui state dengan data baru",
      );
      Logger.debug(
        "$className - getPondListPolling",
        "State sebelum update: ponds=${state.ponds.length}, totalData=${state.totalData}",
      );

      state = state.copyWith(ponds: updatedPonds, totalData: totalData);

      Logger.debug(
        "$className - getPondListPolling",
        "State setelah update: ponds=${state.ponds.length}, totalData=${state.totalData}",
      );

      safeNotifyListeners();
      Logger.info(
        "$className - getPondListPolling",
        "Listener diberi notifikasi",
      );

      Logger.info(
        "$className - getPondListPolling",
        "getPondListPolling berhasil untuk halaman $pageNumber",
      );
      return true;
    } catch (e, st) {
      Logger.error("$className -  getPondListPolling", "Exception: $e\n$st");
      return false;
    }
  }
}
