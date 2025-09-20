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
  final className = "[PondFeedScheduleListLogic]";

  PondFeedScheduleListModel state = PondFeedScheduleListModel();
  late final PondFeedScheduleDeleteDataLogic _deleteUseCase;

  bool _isDisposed = false;
  bool _isInitialized = false;
  late BuildContext _context;

  PondFeedScheduleListLogic() {
    Logger.debug("$className - constructor", "Creating new instance");
    _deleteUseCase = PondFeedScheduleDeleteDataLogic();
    Logger.debug("$className - constructor", "Delete use case initialized");
  }

  // ================= Lifecycle =================
  Future<void> init(BuildContext context) async {
    Logger.debug("$className - init", "START - context: $context");
    
    if (_isInitialized) {
      Logger.info("$className - init", "Already initialized, skipping init()");
      return;
    }
    
    _isInitialized = true;

    _getScheduleList;
    Logger.debug("$className - init", "STATE CHANGE - isInitialized=$_isInitialized");

    _context = context;
    Logger.debug("$className - init", "Context stored: $_context");

    Logger.debug("$className - init", "Calling searchSchedules()");
    await searchSchedules();
    
    Logger.debug("$className - init", "END");
  }

  @override
  void dispose() {
    Logger.debug("$className - dispose", "START");
    
    _isDisposed = true;
    Logger.debug("$className - dispose", "STATE CHANGE - isDisposed=$_isDisposed");
    
    Logger.debug("$className - dispose", "END");
    super.dispose();
  }

  // ================= Helper =================
  void safeNotifyListeners() {
    Logger.debug("$className - safeNotifyListeners", "Called");
    
    if (_isDisposed) {
      Logger.warning("$className - safeNotifyListeners", "Instance disposed, skipping notifyListeners");
      return;
    }
    
    try {
      notifyListeners();
      Logger.debug("$className - safeNotifyListeners", "Listeners notified successfully");
    } catch (e, stackTrace) {
      Logger.error("$className - safeNotifyListeners", "Error in notifyListeners: $e\nStack: $stackTrace");
    }
  }

  // ================= Update state =================
  void updateSortType(String newSortType) {
    Logger.debug("$className - updateSortType", "START - newSortType: $newSortType");
    Logger.debug("$className - updateSortType", "Current sortType: ${state.sortType}");
    
    state = state.copyWith(sortType: newSortType);
    Logger.debug("$className - updateSortType", "STATE CHANGE - sortType=${state.sortType}");
    
    Logger.debug("$className - updateSortType", "Calling searchSchedules()");
    searchSchedules();
    
    Logger.debug("$className - updateSortType", "END");
  }

  void updateOrderBy(String newOrderBy) {
    Logger.debug("$className - updateOrderBy", "START - newOrderBy: $newOrderBy");
    Logger.debug("$className - updateOrderBy", "Current orderBy: ${state.orderBy}");
    
    state = state.copyWith(orderBy: newOrderBy);
    Logger.debug("$className - updateOrderBy", "STATE CHANGE - orderBy=${state.orderBy}");
    
    Logger.debug("$className - updateOrderBy", "Calling searchSchedules()");
    searchSchedules();
    
    Logger.debug("$className - updateOrderBy", "END");
  }

  void resetScroll() {
    Logger.debug("$className - resetScroll", "START");
    Logger.debug("$className - resetScroll", "Current state - schedules: ${state.schedules.length}, lastFetchedPage: ${state.lastFetchedPage}, currentPage: ${state.currentPage}, totalPages: ${state.totalPages}");
    
    state = state.copyWith(
      schedules: [],
      lastFetchedPage: 0,
      currentPage: 1,
      totalPages: 0,
    );
    
    Logger.debug("$className - resetScroll", "STATE CHANGE - schedules: ${state.schedules.length}, lastFetchedPage: ${state.lastFetchedPage}, currentPage: ${state.currentPage}, totalPages: ${state.totalPages}");
    
    safeNotifyListeners();
    Logger.debug("$className - resetScroll", "END");
  }

  // ================= Fetch data =================
  Future<void> searchSchedules() async {
    Logger.debug("$className - searchSchedules", "START");
    
    Logger.debug("$className - searchSchedules", "Calling resetScroll()");
    resetScroll();
    
    Logger.debug("$className - searchSchedules", "Calling loadMoreSchedules()");
    await loadMoreSchedules();
    
    Logger.debug("$className - searchSchedules", "END");
  }

  Future<void> loadMoreSchedules() async {
    Logger.debug("$className - loadMoreSchedules", "START");
    Logger.debug("$className - loadMoreSchedules", "Current state - isFetchingSchedules: ${state.isFetchingSchedules}, lastFetchedPage: ${state.lastFetchedPage}, totalPages: ${state.totalPages}");
    
    if (state.isFetchingSchedules ||
        (state.totalPages > 0 && state.lastFetchedPage >= state.totalPages)) {
      Logger.debug("$className - loadMoreSchedules", "Skipping - already fetching or no more pages");
      return;
    }

    final nextPage = state.lastFetchedPage + 1;
    Logger.debug("$className - loadMoreSchedules", "Next page to fetch: $nextPage");
    
    final success = await _getScheduleList(nextPage);
    Logger.debug("$className - loadMoreSchedules", "_getScheduleList result: $success");
    
    if (success) {
      Logger.debug("$className - loadMoreSchedules", "Updating lastFetchedPage from ${state.lastFetchedPage} to $nextPage");
      state = state.copyWith(lastFetchedPage: nextPage);
      Logger.debug("$className - loadMoreSchedules", "STATE CHANGE - lastFetchedPage=${state.lastFetchedPage}");
    }
    
    Logger.debug("$className - loadMoreSchedules", "END");
  }

  Future<bool> _getScheduleList(int pageNumber) async {
    Logger.debug("$className - _getScheduleList", "START - pageNumber: $pageNumber");
    
    final pondDetailLogic = Provider.of<PondDetailLogic>(_context, listen: false);
    final pondDetail = pondDetailLogic.pondDetailData;
    Logger.debug("$className - _getScheduleList", "Pond detail: ${pondDetail?.id ?? 'null'}");

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.error("$className - _getScheduleList", "Invalid pondDetail.id: ${pondDetail?.id}");
      
      pondDetailLogic.showPopup(
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak ditemukan atau ID tidak valid",
        caller: "_getScheduleList",
      );
      return false;
    }

    Logger.debug("$className - _getScheduleList", "Setting isFetchingSchedules to true");
    state = state.copyWith(isFetchingSchedules: true);
    safeNotifyListeners();

    try {
      final api = ApiMainService();
      final repo = FeedScheduleRepository(api);
      Logger.debug("$className - _getScheduleList", "API and repository initialized");

      Logger.debug("$className - _getScheduleList", "Calling repo.getScheduleList(${pondDetail.id})");
      final response = await repo.getScheduleList(pondDetail.id);
      Logger.debug("$className - _getScheduleList", "API response received: ${response.containsKey('status')}");

      if (response["status"] != "success") {
        Logger.error("$className - _getScheduleList", "API returned non-success status: ${response['status']}");
        
        pondDetailLogic.showPopup(
          status: "error",
          title: "Gagal Memuat",
          message: "Gagal mendapatkan daftar jadwal pakan",
          caller: "_getScheduleList",
        );
        return false;
      }

      final payload = response['payload'];
      Logger.debug("$className - _getScheduleList", "Payload keys: ${payload?.keys.toList() ?? 'null'}");
      
      final List newSchedules = payload?["schedule_list"] ?? [];
      Logger.debug("$className - _getScheduleList", "New schedules count: ${newSchedules.length}");

      final updatedSchedules = List<PondFeedScheduleModel>.from(state.schedules);
      Logger.debug("$className - _getScheduleList", "Current schedules count: ${updatedSchedules.length}");
      
      for (var s in newSchedules) {
        final schedule = PondFeedScheduleModel.fromJson(s);
        Logger.debug("$className - _getScheduleList", "Processing schedule ID: ${schedule.id}");
        
        if (!updatedSchedules.any((d) => d.id == schedule.id)) {
          Logger.debug("$className - _getScheduleList", "Adding new schedule ID: ${schedule.id}");
          updatedSchedules.add(schedule);
        } else {
          Logger.debug("$className - _getScheduleList", "Skipping duplicate schedule ID: ${schedule.id}");
        }
      }

      final totalData = payload?["total_data"] ?? 0;
      final totalPages = (totalData / state.pageSize).ceil();
      Logger.debug("$className - _getScheduleList", "Total data: $totalData, Page size: ${state.pageSize}, Total pages: $totalPages");

      state = state.copyWith(
        schedules: updatedSchedules,
        totalData: totalData,
        totalPages: totalPages,
        currentPage: pageNumber,
      );
      
      Logger.debug("$className - _getScheduleList", "STATE CHANGE - schedules: ${state.schedules.length}, totalData: $totalData, totalPages: $totalPages, currentPage: $pageNumber");
      
      Logger.info("$className - _getScheduleList", "Successfully fetched ${newSchedules.length} schedules");
      return true;
    } catch (e, stackTrace) {
      Logger.error("$className - _getScheduleList", "Exception in _getScheduleList: $e\nStack: $stackTrace");
      
      pondDetailLogic.showPopup(
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal mengambil data jadwal pakan",
        caller: "_getScheduleList",
      );
      return false;
    } finally {
      Logger.debug("$className - _getScheduleList", "Setting isFetchingSchedules to false");
      state = state.copyWith(isFetchingSchedules: false);
      safeNotifyListeners();
      Logger.debug("$className - _getScheduleList", "END");
    }
  }

  // ================= Delete schedule =================
  Future<void> deleteSchedule(BuildContext context, int scheduleId) async {
    Logger.debug("$className - deleteSchedule", "START - scheduleId: $scheduleId");
    
    final pondDetailLogic = Provider.of<PondDetailLogic>(context, listen: false);
    Logger.debug("$className - deleteSchedule", "PondDetailLogic obtained");

    Logger.debug("$className - deleteSchedule", "Showing confirmation dialog");
    pondDetailLogic.showConfirm(
      title: "Konfirmasi Hapus",
      message: "Apakah kamu yakin ingin menghapus jadwal ini?",
      confirmText: "Ya",
      onConfirm: () {
        Logger.debug("$className - deleteSchedule", "User confirmed deletion, calling onDeleteConfirm");
        onDeleteConfirm(context, scheduleId);
      },
      onCancel: () {
        Logger.debug("$className - deleteSchedule", "User cancelled deletion");
      },
    );
    
    Logger.debug("$className - deleteSchedule", "END");
  }

  Future<void> onDeleteConfirm(BuildContext context, int scheduleId) async {
    Logger.debug("$className - onDeleteConfirm", "START - scheduleId: $scheduleId");
    
    final pondDetail = Provider.of<PondDetailLogic>(context, listen: false).pondDetailData;
    Logger.debug("$className - onDeleteConfirm", "Pond detail: ${pondDetail?.id ?? 'null'}");

    if (pondDetail == null || pondDetail.id <= 0) {
      Logger.error("$className - onDeleteConfirm", "Invalid pondDetail.id: ${pondDetail?.id}");
      
      Provider.of<PondDetailLogic>(context, listen: false).showPopup(
        status: "error",
        title: "Data Tidak Valid",
        message: "Kolam tidak ditemukan atau ID tidak valid",
        caller: "onDeleteConfirm",
      );
      return;
    }

    Logger.debug("$className - onDeleteConfirm", "Setting isDeletingSchedule to true");
    state = state.copyWith(isDeletingSchedule: true);
    safeNotifyListeners();

    try {
      Logger.debug("$className - onDeleteConfirm", "Calling delete use case with scheduleId: $scheduleId, pondId: ${pondDetail.id}");
      final response = await _deleteUseCase.call(
        scheduleId: scheduleId,
        pondId: pondDetail.id,
      );
      
      Logger.debug("$className - onDeleteConfirm", "Delete response: ${response.containsKey('payload')}");

      if (response['payload']?["status"] != "success") {
        Logger.error("$className - onDeleteConfirm", "Delete failed with status: ${response['payload']?['status']}");
        
        Provider.of<PondDetailLogic>(context, listen: false).showPopup(
          status: "error",
          title: "Gagal Hapus",
          message: "Gagal menghapus jadwal pakan",
          caller: "onDeleteConfirm",
        );
        return;
      }

      Logger.debug("$className - onDeleteConfirm", "Delete successful, calling searchSchedules()");
      await searchSchedules();

      Provider.of<PondDetailLogic>(context, listen: false).showPopup(
        status: "success",
        title: "Berhasil",
        message: "Jadwal pakan berhasil dihapus",
        caller: "onDeleteConfirm",
      );
      
      Logger.info("$className - onDeleteConfirm", "Schedule $scheduleId deleted successfully");
    } catch (e, stackTrace) {
      Logger.error("$className - onDeleteConfirm", "Exception in onDeleteConfirm: $e\nStack: $stackTrace");
      
      Provider.of<PondDetailLogic>(context, listen: false).showPopup(
        status: "error",
        title: "Terjadi Kesalahan",
        message: "Gagal menghapus jadwal pakan",
        caller: "onDeleteConfirm",
      );
    } finally {
      Logger.debug("$className - onDeleteConfirm", "Setting isDeletingSchedule to false");
      state = state.copyWith(isDeletingSchedule: false);
      safeNotifyListeners();
      Logger.debug("$className - onDeleteConfirm", "END");
    }
  }

  // ================= UI helper =================
  bool isExpanded(int scheduleId) {
    final isExpanded = state.expandedSchedules.contains(scheduleId);
    Logger.debug("$className - isExpanded", "scheduleId: $scheduleId, isExpanded: $isExpanded");
    return isExpanded;
  }

  void toggleExpanded(int scheduleId) {
    Logger.debug("$className - toggleExpanded", "START - scheduleId: $scheduleId");
    Logger.debug("$className - toggleExpanded", "Current expanded schedules: ${state.expandedSchedules}");
    
    final updatedExpanded = Set<int>.from(state.expandedSchedules);
    if (updatedExpanded.contains(scheduleId)) {
      Logger.debug("$className - toggleExpanded", "Removing scheduleId: $scheduleId from expanded");
      updatedExpanded.remove(scheduleId);
    } else {
      Logger.debug("$className - toggleExpanded", "Adding scheduleId: $scheduleId to expanded");
      updatedExpanded.add(scheduleId);
    }
    
    state = state.copyWith(expandedSchedules: updatedExpanded);
    Logger.debug("$className - toggleExpanded", "STATE CHANGE - expandedSchedules: ${state.expandedSchedules}");
    
    safeNotifyListeners();
    Logger.debug("$className - toggleExpanded", "END");
  }
}