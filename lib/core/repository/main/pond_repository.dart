// lib/core/repository/main/pond_repository.dart

// lib/core/repository/main/pond_repository.dart

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';

class PondRepository {
  final ApiMainService api;

  PondRepository(this.api);

  Future<Map<String, dynamic>> getPondList({
    required int organizationId,
    required int pageNumber,
    required int pageSize,
    String? filter,
    String? orderBy,
    int? st,
    String? sortType,
    int? cityId,
  }) async {
    return await api.process(
      processName: "get_pond_list",
      params: {
        "organization_id": organizationId,
        "page_number": pageNumber,
        "page_size": pageSize,
        if (filter != null) "filter": filter,
        if (orderBy != null) "order_by": orderBy,
        if (st != null) "st": st,
        if (sortType != null) "sort_type": sortType,
        if (cityId != null) "city_id": cityId,
      },
    );
  }

  Future<Map<String, dynamic>> getAvailableProvinceList(
    int organizationId,
  ) async {
    return await api.process(
      processName: "get_available_province_list",
      params: {"organization_id": organizationId},
    );
  }

  Future<Map<String, dynamic>> getAvailableCityList({
    required int organizationId,
    required int provinceId,
  }) async {
    return await api.process(
      processName: "get_available_city_list",
      params: {"organization_id": organizationId, "province_id": provinceId},
    );
  }

  Future<Map<String, dynamic>> getPondDetail(int pondId) async {
    return await api.process(
      processName: "get_pond_detail",
      params: {"pond_id": pondId},
    );
  }

  Future<Map<String, dynamic>> getPondActivityList({
    required int pondId,
    required int pageNumber,
    required int pageSize,
    String? activityType,
    String? filter,
    String? orderBy,
    String? sortType,
  }) async {
    return await api.process(
      processName: "get_pond_activity_list",
      params: {
        "pond_id": pondId,
        "page_number": pageNumber,
        "page_size": pageSize,
        if (activityType != null) "activity_type": activityType,
        if (filter != null) "filter": filter,
        if (orderBy != null) "order_by": orderBy,
        if (sortType != null) "sort_type": sortType,
      },
    );
  }
}
