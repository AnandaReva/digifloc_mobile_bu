import 'package:digifloc_mobile_service/features/feed_scheedule/model/feed_schedule_model.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/core/utils/requestHelper.dart.txt';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

import 'package:provider/provider.dart';

class FeedScheduleListLogic extends ChangeNotifier {
  bool isInitialized = false;
  late BuildContext _context;

  String sortType = "desc";
  String orderBy = "schedule";
  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingSchedules = false;
  bool isDeletingSchedule = false;

  List<FeedScheduleModel> schedules = [];

  Future<void> init(BuildContext context) async {
    if (isInitialized) return;
    isInitialized = true;

    _context = context;
    Logger.debug("FeedScheduleListLogic", "Initializing...");
    await _searchSchedules();
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (_) {}
  }

  void updateSortType(String newSortType) {
    sortType = newSortType;
    _searchSchedules();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    _searchSchedules();
  }

  void resetScroll() {
    schedules.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  Future<void> _searchSchedules() async {
    resetScroll();
    await loadMoreSchedules();
  }

  Future<void> loadMoreSchedules() async {
    if (isFetchingSchedules ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }

    final nextPage = lastFetchedPage + 1;
    final success = await _getScheduleList(nextPage);
    if (success) lastFetchedPage = nextPage;
  }

  Future<bool> _getScheduleList(int pageNumber) async {
    if (GlobalVar.currPondId <= 0) return false;
    isFetchingSchedules = true;
    safeNotifyListeners();

    try {
      final params = {
        "pond_id": GlobalVar.currPondId,
        "order_by": orderBy,
        "sort_type": sortType,
        "page_number": pageNumber,
        "page_size": pageSize,
      };

      final response = await RequestHelper.mainProcess(
        processName: "get_schedule_list",
        params: params,
      );

      if (response["status"] != "success") {
        Provider.of<PondDetailPageLogic>(_context, listen: false)
            .HandleProcessResponse(
              response['error_code'],
              "Gagal mendapatkan daftar jadwal pakan",
            );
        return false;
      }

      final payload = response['payload'];
      totalData = payload["total_data"];
      final List newSchedules = payload["schedule_list"] ?? [];

      for (var s in newSchedules) {
        final schedule = ScheduleModel.fromJson(s);
        if (!schedules.any((d) => d.id == schedule.id)) {
          schedules.add(schedule);
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      Provider.of<PondDetailPageLogic>(_context, listen: false)
          .HandleProcessResponse("500", "Gagal mendapatkan daftar jadwal pakan");
      return false;
    } finally {
      isFetchingSchedules = false;
      safeNotifyListeners();
    }
  }

  Future<bool> deleteSchedule(int scheduleId) async {
    isDeletingSchedule = true;
    safeNotifyListeners();

    try {
      final params = {"schedule_id": scheduleId, "pond_id": GlobalVar.currPondId};

      final response = await RequestHelper.mainProcess(
        processName: "delete_schedule_data",
        params: params,
      );

      if (response['payload']?["status"] != "success") {
        Provider.of<PondDetailPageLogic>(_context, listen: false)
            .HandleProcessResponse(
              response['error_code'],
              "Gagal menghapus jadwal pakan",
            );
        return false;
      }

      schedules.removeWhere((item) => item.id == scheduleId);

      Provider.of<PondDetailPageLogic>(_context, listen: false)
          .HandleProcessResponse("000", "Berhasil menghapus jadwal pakan");

      safeNotifyListeners();
      return true;
    } catch (e) {
      Logger.debug("deleteSchedule", "Exception: $e");
      return false;
    } finally {
      isDeletingSchedule = false;
      safeNotifyListeners();
    }
  }

  // ============ UI helper ============ //
  final Set<int> _expandedSchedules = {};

  bool isExpanded(int scheduleId) => _expandedSchedules.contains(scheduleId);

  void toggleExpanded(int scheduleId) {
    if (_expandedSchedules.contains(scheduleId)) {
      _expandedSchedules.remove(scheduleId);
    } else {
      _expandedSchedules.add(scheduleId);
    }
    safeNotifyListeners();
  }
}
