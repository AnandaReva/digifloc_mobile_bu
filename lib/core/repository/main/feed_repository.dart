
// lib/core/repository/main/feed_repository.dart


import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';

class FeedRepository {
  final ApiMainService api;

  FeedRepository(this.api);

  Future<Map<String, dynamic>> getFeedDetail(int pondId) async {
    return await api.process(
      processName: "get_feed_detail",
      params: {
        "pond_id": pondId,
      },
    );
  }
}
