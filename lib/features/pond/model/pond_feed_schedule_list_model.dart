import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_model.dart';


class PondFeedScheduleListModel {
  bool isInitialized;
  String sortType;
  String orderBy;
  int pageSize;
  int currentPage;
  int totalPages;
  int totalData;
  int lastFetchedPage;
  bool isFetchingSchedules;
  bool isDeletingSchedule;

  /// Data jadwal pakan langsung sebagai List<PondFeedScheduleModel>
  List<PondFeedScheduleModel> schedules;

  /// Set untuk menyimpan jadwal yang sedang di-expand UI
  Set<int> expandedSchedules;

  PondFeedScheduleListModel({
    this.isInitialized = false,
    this.sortType = "desc",
    this.orderBy = "schedule",
    this.pageSize = 10,
    this.currentPage = 1,
    this.totalPages = 0,
    this.totalData = 0,
    this.lastFetchedPage = 0,
    this.isFetchingSchedules = false,
    this.isDeletingSchedule = false,
    List<PondFeedScheduleModel>? schedules,
    Set<int>? expandedSchedules,
  })  : schedules = schedules ?? [],
        expandedSchedules = expandedSchedules ?? {};

  /// copyWith untuk update sebagian state
  PondFeedScheduleListModel copyWith({
    bool? isInitialized,
    String? sortType,
    String? orderBy,
    int? pageSize,
    int? currentPage,
    int? totalPages,
    int? totalData,
    int? lastFetchedPage,
    bool? isFetchingSchedules,
    bool? isDeletingSchedule,
    List<PondFeedScheduleModel>? schedules,
    Set<int>? expandedSchedules,
  }) {
    return PondFeedScheduleListModel(
      isInitialized: isInitialized ?? this.isInitialized,
      sortType: sortType ?? this.sortType,
      orderBy: orderBy ?? this.orderBy,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalData: totalData ?? this.totalData,
      lastFetchedPage: lastFetchedPage ?? this.lastFetchedPage,
      isFetchingSchedules: isFetchingSchedules ?? this.isFetchingSchedules,
      isDeletingSchedule: isDeletingSchedule ?? this.isDeletingSchedule,
      schedules: schedules ?? List.from(this.schedules),
      expandedSchedules: expandedSchedules ?? Set.from(this.expandedSchedules),
    );
  }
}
