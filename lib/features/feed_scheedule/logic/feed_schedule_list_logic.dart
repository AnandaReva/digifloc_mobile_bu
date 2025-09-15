import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/feed_scheedule/logic/feed_schedule_delete_data.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/logic/pond_detail_logic.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';

import 'package:digifloc_mobile_service/features/feed_scheedule/model/feed_schedule_model.dart';
import 'package:digifloc_mobile_service/features/feed_scheedule/model/feed_schedule_list_model.dart';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:provider/provider.dart';

class FeedScheduleListLogic extends ChangeNotifier {
  FeedScheduleListModel state = FeedScheduleListModel();

  late final FeedScheduleDeleteData _deleteUseCase;

  FeedScheduleListLogic() {
    _deleteUseCase = FeedScheduleDeleteData();
  }

  late BuildContext _context;

  Future<void> init(BuildContext context) async {
    if (state.isInitialized) return;
    _context = context;
    Logger.debug("FeedScheduleListLogic", "Initializing...");
    state = state.copyWith(isInitialized: true);
    await _searchSchedules();
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (_) {}
  }

  void updateSortType(String newSortType) {
    state = state.copyWith(sortType: newSortType);
    _searchSchedules();
  }

  void updateOrderBy(String newOrderBy) {
    state = state.copyWith(orderBy: newOrderBy);
    _searchSchedules();
  }

  void resetScroll() {
    state = state.copyWith(
      schedules: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    safeNotifyListeners();
  }

  Future<void> _searchSchedules() async {
    resetScroll();
    await loadMoreSchedules();
  }

  Future<void> loadMoreSchedules() async {
    if (state.isFetchingSchedules ||
        (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages)) {
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    final success = await _getScheduleList(nextPage);
    if (success) {
      state = state.copyWith(lastFetchedPage: nextPage);
    }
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

  Future<bool> _getScheduleList(int pageNumber) async {
    final pondDetail = Provider.of<PondDetailLogic>(
      _context,
      listen: false,
    ).pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.debug(
        "[FeedScheduleListLogic] - _getScheduleList",
        "Invalid pond detail.id",
      );
      ShowPopup(
        _context,
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak ditemukan atau ID tidak valid",
      );
      return false;
    }
    state = state.copyWith(isFetchingSchedules: true);
    safeNotifyListeners();

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);

      final response = await repo.getScheduleList(pondDetail.id);

      if (response["status"] != "success") {
        ShowPopup(
          _context,
          status: "error",
          title: "Gagal Memuat",
          message: "Gagal mendapatkan daftar jadwal pakan",
        );
        return false;
      }

      final payload = response['payload'];
      final List newSchedules = payload["schedule_list"] ?? [];

      final updatedSchedules = List<FeedScheduleModel>.from(state.schedules);
      for (var s in newSchedules) {
        final schedule = FeedScheduleModel.fromJson(s);
        if (!updatedSchedules.any((d) => d.id == schedule.id)) {
          updatedSchedules.add(schedule);
        }
      }

      final totalData = payload["total_data"];
      final totalPages = (totalData / state.pageSize).ceil();

      state = state.copyWith(
        schedules: updatedSchedules,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
      );

      return true;
    } catch (e) {
      Logger.debug("FeedScheduleListLogic", "Exception: $e");
      ShowPopup(
        _context,
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal mengambil data jadwal pakan",
      );
      return false;
    } finally {
      state = state.copyWith(isFetchingSchedules: false);
      safeNotifyListeners();
    }
  }

  Future<bool> deleteSchedule(int scheduleId) async {
    final pondDetail = Provider.of<PondDetailLogic>(
      _context,
      listen: false,
    ).pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.debug(
        "[FeedScheduleListLogic] - deleteSchedule",
        "Invalid pond detail.id",
      );
      ShowPopup(
        _context,
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak ditemukan atau ID tidak valid",
      );
      return false;
    }

    state = state.copyWith(isDeletingSchedule: true);
    safeNotifyListeners();

    try {
      final response = await _deleteUseCase.call(
        scheduleId: scheduleId,
        pondId: pondDetail.id,
      );

      if (response['payload']?["status"] != "success") {
        ShowPopup(
          _context,
          status: "error",
          title: "Gagal Hapus",
          message: "Gagal menghapus jadwal pakan",
        );
        return false;
      }

      final updatedSchedules = List<FeedScheduleModel>.from(state.schedules)
        ..removeWhere((item) => item.id == scheduleId);

      state = state.copyWith(schedules: updatedSchedules);
      safeNotifyListeners();

      ShowPopup(
        _context,
        status: "success",
        title: "Berhasil",
        message: "Jadwal pakan berhasil dihapus",
      );

      return true;
    } catch (e) {
      Logger.debug("deleteSchedule", "Exception: $e");
      ShowPopup(
        _context,
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal menghapus jadwal pakan",
      );
      return false;
    } finally {
      state = state.copyWith(isDeletingSchedule: false);
      safeNotifyListeners();
    }
  }

  // ============ UI helper ============ //

  bool isExpanded(int scheduleId) =>
      state.expandedSchedules.contains(scheduleId);

  void toggleExpanded(int scheduleId) {
    final updatedExpanded = Set<int>.from(state.expandedSchedules);
    if (updatedExpanded.contains(scheduleId)) {
      updatedExpanded.remove(scheduleId);
    } else {
      updatedExpanded.add(scheduleId);
    }
    state = state.copyWith(expandedSchedules: updatedExpanded);
    safeNotifyListeners();
  }
}
