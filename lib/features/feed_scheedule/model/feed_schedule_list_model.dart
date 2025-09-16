import 'feed_schedule_model.dart';

class FeedScheduleListModel {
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

  /// Data jadwal pakan langsung sebagai List<FeedScheduleModel>
  List<FeedScheduleModel> schedules;

  /// Set untuk menyimpan jadwal yang sedang di-expand UI
  Set<int> expandedSchedules;

  FeedScheduleListModel({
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
    List<FeedScheduleModel>? schedules,
    Set<int>? expandedSchedules,
  })  : schedules = schedules ?? [],
        expandedSchedules = expandedSchedules ?? {};

  /// copyWith untuk update sebagian state
  FeedScheduleListModel copyWith({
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
    List<FeedScheduleModel>? schedules,
    Set<int>? expandedSchedules,
  }) {
    return FeedScheduleListModel(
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
