// lib/core/repository/main/schedule_repository.dart


import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';

class FeedScheduleRepository {
  final ApiMainService api;

  FeedScheduleRepository(this.api);

  Future<Map<String, dynamic>> getScheduleList(int pondId) async {
    return await api.process(
      processName: "get_pond_feed_schedule_list",
      params: {
        "pond_id": pondId,
      },
    );
  }

  Future<Map<String, dynamic>> getScheduleDetail(int scheduleId) async {
    return await api.process(
      processName: "get_pond_feed_schedule_detail",
      params: {
        "schedule_id": scheduleId,
      },
    );
  }

  Future<Map<String, dynamic>> addScheduleData({
    required int unitId,
    required String schedule,
    required dynamic scheduledFeedWeight,
    required String description,
  }) async {
    return await api.process(
      processName: "add_pond_feed_schedule_data",
      params: {
        "unit_id": unitId,
        "schedule": schedule,
        "scheduled_feed_weight": scheduledFeedWeight,
        "description": description,
      },
    );
  }

  Future<Map<String, dynamic>> deleteSchedule({
    required int scheduleId,
    required int pondId,
  }) async {
    return await api.process(
      processName: "delete_pond_feed_schedule_data",
      params: {
        "schedule_id": scheduleId,
        "pond_id": pondId,
      },
    );
  }
}
