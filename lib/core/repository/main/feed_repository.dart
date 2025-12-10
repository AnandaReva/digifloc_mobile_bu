// lib/core/repository/main/feed_repository.dart

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';

class FeedRepository {
  final ApiMainService api;

  FeedRepository(this.api);

  Future<Map<String, dynamic>> getFeedDetail(int pondId) async {
    return await api.process(
      processName: "get_feed_detail",
      params: {"pond_id": pondId},
    );
  }

  Future<Map<String, dynamic>> updateFeedData({
    required int unitId,
    double? dispenseWeight,
    double? feedCapacity,
    double? currentFeedWeight,
    int? feedSt,
  }) async {
    final Map<String, dynamic> params = {"unit_id": unitId};
    if (dispenseWeight != null) params["dispense_weight"] = dispenseWeight;
    if (feedCapacity != null) params["feed_capacity"] = feedCapacity;
    if (currentFeedWeight != null) {
      params["current_feed_weight"] = currentFeedWeight;
    }
    if (feedSt != null) params["feed_st"] = feedSt;

    return await api.process(processName: "update_feed_data", params: params);
  }
}
