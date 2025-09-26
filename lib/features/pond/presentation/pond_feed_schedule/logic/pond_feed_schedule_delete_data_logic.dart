import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_schedule_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_schedule_model.dart';

class PondFeedScheduleDeleteDataLogic {
  Future<bool> deletePondscheduleDta({
    required int scheduleId,
    required int pondId,
    required List<PondFeedScheduleModel> schedules, // ubah tipe
    required Function(List<PondFeedScheduleModel>) onUpdateList, // ubah tipe
    required Function(String code, String message) onError,
    required Function(int newTotalData) onUpdateTotalData,
    required int totalData,
  }) async {
    LoadingSpinnerLogic.show();

    // simpan sementara notifikasi yang akan dihapus
    final removedSchedule = schedules.firstWhere(
      (item) => item.id == scheduleId,
      orElse: () => PondFeedScheduleModel(
        id: -1,
        schedule: '',
        scheduleFeedWeight: 0,
        description: '',
      ),
    );

    // hapus dulu dari UI biar responsif
    final updatedList = List<PondFeedScheduleModel>.from(schedules)
      ..removeWhere((item) => item.id == scheduleId);

    onUpdateList(updatedList);
    final api = ApiMainService();
    final repo = FeedScheduleRepository(api);

    try {
      final response = await repo.deleteSchedule(
        scheduleId: scheduleId,
        pondId: pondId,
      );

      final errorCode = response["error_code"];
      if (errorCode != "000") {
        Logger.error(
          "[PondFeedScheduleDeleteDataLogic] - deletePondscheduleDta",
          "ErrorCode: $errorCode",
        );
        return false;
      }

      final payload = response["payload"];
      if (payload == null || payload["status"] != "success") {
        if (removedSchedule.id != -1) {
          updatedList.insert(0, removedSchedule);
          onUpdateList(updatedList);
        }
        onError("500", "Failed to delete schedule data");
        return false;
      }

      final newTotal = totalData - 1;
      Logger.debug(
        "PondFeedScheduleDeleteDataLogic",
        "New total schedule list data  $newTotal",
      );
      onUpdateTotalData(newTotal);
      LoadingSpinnerLogic.hide();
      return true;
    } catch (e, stackTrace) {
      Logger.error(
        "PondFeedScheduleDeleteDataLogic",
        "Exception in deletePondscheduleDta: $e\nStack: $stackTrace",
      );

      if (removedSchedule.id != -1) {
        updatedList.insert(0, removedSchedule);
        onUpdateList(updatedList);
      }
      onError("500", "Exception occurred while deleting schedule data");
      LoadingSpinnerLogic.hide();
      return false;
    }
  }
}
