import 'package:digifloc_mobile_service/features/pond/pond_detail/model/pond_model.dart';

class PondListModel {
  String filter;
  String sortType;
  String orderBy;
  int? status;
  int? provinceFilter;
  int? cityFilter;

  int pageSize;
  int currentPage;
  int totalPages;
  int totalData;
  int lastFetchedPage;

  bool isFetchingPonds;
  bool isFetchingPondDetail;

  List<PondModel> ponds;

  int? currProvinceId;

  bool isFetchingAvailableProvinces;
  bool isFetchingAvailableCities;

  List<Map<String, dynamic>> availableProvinces;
  List<Map<String, dynamic>> availableCities;

  PondListModel({
    this.filter = "",
    this.sortType = "desc",
    this.orderBy = "timestamp",
    this.status,
    this.provinceFilter,
    this.cityFilter,
    this.pageSize = 10,
    this.currentPage = 1,
    this.totalPages = 0,
    this.totalData = 0,
    this.lastFetchedPage = 0,
    this.isFetchingPonds = false,
    this.isFetchingPondDetail = false,
    this.ponds = const [],
    this.currProvinceId,
    this.isFetchingAvailableProvinces = false,
    this.isFetchingAvailableCities = false,
    this.availableProvinces = const [],
    this.availableCities = const [],
  });

  /// copyWith untuk update sebagian state
  PondListModel copyWith({
    String? filter,
    String? sortType,
    String? orderBy,
    int? status,
    int? provinceFilter,
    int? cityFilter,
    int? pageSize,
    int? currentPage,
    int? totalPages,
    int? totalData,
    int? lastFetchedPage,
    bool? isFetchingPonds,
    bool? isFetchingPondDetail,
    List<PondModel>? ponds,
    int? currProvinceId,
    bool? isFetchingAvailableProvinces,
    bool? isFetchingAvailableCities,
    List<Map<String, dynamic>>? availableProvinces,
    List<Map<String, dynamic>>? availableCities,
  }) {
    return PondListModel(
      filter: filter ?? this.filter,
      sortType: sortType ?? this.sortType,
      orderBy: orderBy ?? this.orderBy,
      status: status ?? this.status,
      provinceFilter: provinceFilter ?? this.provinceFilter,
      cityFilter: cityFilter ?? this.cityFilter,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalData: totalData ?? this.totalData,
      lastFetchedPage: lastFetchedPage ?? this.lastFetchedPage,
      isFetchingPonds: isFetchingPonds ?? this.isFetchingPonds,
      isFetchingPondDetail: isFetchingPondDetail ?? this.isFetchingPondDetail,
      ponds: ponds ?? this.ponds,
      currProvinceId: currProvinceId ?? this.currProvinceId,
      isFetchingAvailableProvinces:
          isFetchingAvailableProvinces ?? this.isFetchingAvailableProvinces,
      isFetchingAvailableCities:
          isFetchingAvailableCities ?? this.isFetchingAvailableCities,
      availableProvinces: availableProvinces ?? this.availableProvinces,
      availableCities: availableCities ?? this.availableCities,
    );
  }

  /// Helper: convert list json menjadi list PondDetailModel
  static List<PondModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => PondModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
