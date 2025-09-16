import 'package:digifloc_mobile_service/features/pond/pond_activity/model/pond_activity_model.dart';

/// =================== PondActivityListModel ===================
class PondActivityListModel {
  final String sortType;
  final String orderBy;
  final String activityType;
  final int pageSize;
  final int currentPage;
  final int totalPages;
  final int totalData;
  final int lastFetchedPage;
  final bool isFetchingPondActivities;
  final List<PondActivityModel> pondActivities;

  PondActivityListModel({
    this.sortType = "desc",
    this.orderBy = "timestamp",
    this.activityType = "",
    this.pageSize = 10,
    this.currentPage = 1,
    this.totalPages = 0,
    this.totalData = 0,
    this.lastFetchedPage = 0,
    this.isFetchingPondActivities = false,
    this.pondActivities = const [],
  });

  PondActivityListModel copyWith({
    String? sortType,
    String? orderBy,
    String? activityType,
    int? pageSize,
    int? currentPage,
    int? totalPages,
    int? totalData,
    int? lastFetchedPage,
    bool? isFetchingPondActivities,
    List<PondActivityModel>? pondActivities,
  }) {
    return PondActivityListModel(
      sortType: sortType ?? this.sortType,
      orderBy: orderBy ?? this.orderBy,
      activityType: activityType ?? this.activityType,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalData: totalData ?? this.totalData,
      lastFetchedPage: lastFetchedPage ?? this.lastFetchedPage,
      isFetchingPondActivities:
          isFetchingPondActivities ?? this.isFetchingPondActivities,
      pondActivities: pondActivities ?? this.pondActivities,
    );
  }

  /// Helper: convert JSON list ke list PondActivityModel
  static List<PondActivityModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => PondActivityModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
