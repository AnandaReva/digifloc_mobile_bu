import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/logic/pond_feed_schedule_delete_data_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';


import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_list_model.dart';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleListLogic extends ChangeNotifier {
  PondFeedScheduleListModel state = PondFeedScheduleListModel();

  late final PondFeedScheduleDeleteDataLogic _deleteUseCase;

  FeedScheduleListLogic() {
    _deleteUseCase = PondFeedScheduleDeleteDataLogic();
  }

  late BuildContext _context;

  Future<void> init(BuildContext context) async {
    if (state.isInitialized) return;
    _context = context;
    Logger.debug("FeedScheduleListLogic", "Initializing...");
    state = state.copyWith(isInitialized: true);
    await SearchSchedules();
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (_) {}
  }

  void updateSortType(String newSortType) {
    state = state.copyWith(sortType: newSortType);
    SearchSchedules();
  }

  void updateOrderBy(String newOrderBy) {
    state = state.copyWith(orderBy: newOrderBy);
    SearchSchedules();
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

  Future<void> SearchSchedules() async {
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

  Future<bool> _getScheduleList(int pageNumber) async {
    // Ambil PondDetailLogic sekaligus pondDetail
    final pondDetailLogic = Provider.of<PondDetailLogic>(
      _context,
      listen: false,
    );
    final pondDetail = pondDetailLogic.pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.debug(
        "[FeedScheduleListLogic] - _getScheduleList",
        "Invalid pond detail.id",
      );
     /*  pondDetailLogic.ShowPopupInfo(
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak ditemukan atau ID tidak valid",
      ); */
      return false;
    }

    state = state.copyWith(isFetchingSchedules: true);
    safeNotifyListeners();

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);

      final response = await repo.getScheduleList(pondDetail.id);

      if (response["status"] != "success") {
       /*  pondDetailLogic.ShowPopupInfo(
          status: "error",
          title: "Gagal Memuat",
          message: "Gagal mendapatkan daftar jadwal pakan",
        ); */
        return false;
      }

      final payload = response['payload'];
      final List newSchedules = payload["schedule_list"] ?? [];

      final updatedSchedules = List<PondFeedScheduleModel>.from(state.schedules);
      for (var s in newSchedules) {
        final schedule = PondFeedScheduleModel.fromJson(s);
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
   /*    pondDetailLogic.ShowPopupInfo(
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal mengambil data jadwal pakan",
      ); */
      return false;
    } finally {
      state = state.copyWith(isFetchingSchedules: false);
      safeNotifyListeners();
    }
  }

  Future<void> deleteSchedule(BuildContext context, int scheduleId) async {
    final pondDetailLogic = Provider.of<PondDetailLogic>(
      context,
      listen: false,
    );

    // Tampilkan popup konfirmasi
   /*  bool confirmed = await pondDetailLogic.ShowPopupConfirm(
      title: "Konfirmasi Hapus",
      message: "Apakah kamu yakin ingin menghapus jadwal ini?",
    );

    if (!confirmed) return;  */
    await onDeleteConfirm(context, scheduleId);
  }

  Future<void> onDeleteConfirm(BuildContext context, int scheduleId) async {
    final pondDetail = Provider.of<PondDetailLogic>(
      context,
      listen: false,
    ).pondDetailData;

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.debug(
        "[FeedScheduleListLogic] - onDeleteConfirm",
        "Invalid pond detail.id",
      );
    /*   Provider.of<PondDetailLogic>(context, listen: false).ShowPopupInfo(
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak ditemukan atau ID tidak valid",
      ); */
      return;
    }

    state = state.copyWith(isDeletingSchedule: true);
    safeNotifyListeners();

    try {
      final response = await _deleteUseCase.call(
        scheduleId: scheduleId,
        pondId: pondDetail.id,
      );

      if (response['payload']?["status"] != "success") {
        /* Provider.of<PondDetailLogic>(context, listen: false).ShowPopupInfo(
          status: "error",
          title: "Gagal Hapus",
          message: "Gagal menghapus jadwal pakan",
        ); */
        return;
      }

      // Jika berhasil, panggil searchSchedules untuk refresh data
      await SearchSchedules();

      /* Provider.of<PondDetailLogic>(context, listen: false).ShowPopupInfo(
        status: "success",
        title: "Berhasil",
        message: "Jadwal pakan berhasil dihapus",
      ); */
    } catch (e) {
      Logger.debug("onDeleteConfirm", "Exception: $e");
      /* Provider.of<PondDetailLogic>(context, listen: false).ShowPopupInfo(
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal menghapus jadwal pakan",
      ); */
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
