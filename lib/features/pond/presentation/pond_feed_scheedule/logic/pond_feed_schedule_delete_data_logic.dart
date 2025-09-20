import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';

class PondFeedScheduleDeleteDataLogic {
  final FeedScheduleRepository repository;

  PondFeedScheduleDeleteDataLogic({FeedScheduleRepository? repository})
    : repository = repository ?? FeedScheduleRepository(ApiMainService());

  Future<Map<String, dynamic>> call({
    required int scheduleId,
    required int pondId,
  }) async {
    return await repository.deleteSchedule(
      scheduleId: scheduleId,
      pondId: pondId,
    );
  }
}
