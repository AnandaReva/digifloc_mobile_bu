import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/notification_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/model/notification_model.dart';

class NotificationDeleteDataLogic {
  Future<bool> deleteUserNotification({
    required int notificationId,
    required List<NotificationModel> notifications, // ubah tipe
    required Function(List<NotificationModel>) onUpdateList, // ubah tipe
    required Function(String code, String message) onError,
    required Function(int newTotalData) onUpdateTotalData,
    required int totalData,
  }) async {
    LoadingSpinnerLogic.show();

    // simpan sementara notifikasi yang akan dihapus
    final removedNotif = notifications.firstWhere(
      (item) => item.id == notificationId,
      orElse: () => NotificationModel(id: -1, type: '', title: "", message: ""),
    );

    // hapus dulu dari UI biar responsif
    final updatedList = List<NotificationModel>.from(notifications)
      ..removeWhere((item) => item.id == notificationId);

    onUpdateList(updatedList);
    final api = ApiMainService();
    final repo = NotificationRepository(api);

    try {
      final response = await repo.deleteUserNotification(notificationId);

      final errorCode = response["error_code"];
      if (errorCode != "000") {
        Logger.error(
          "[NotificationListLogic] - _getNotificationList",
          "ErrorCode: $errorCode",
        );
        return false;
      }

      final payload = response["payload"];
      if (payload == null || payload["status"] != "success") {
        if (removedNotif.id != -1) {
          updatedList.insert(0, removedNotif);
          onUpdateList(updatedList);
        }
        onError("500", "Failed to delete notification");
        return false;
      }

      final newTotal = totalData - 1;
      Logger.debug(
        "DeleteNotificationLogic",
        "New total notification list data  $newTotal"
      );
      onUpdateTotalData(newTotal);

      Logger.debug(
        "DeleteNotificationLogic",
        "Notifikasi with ID $notificationId successfully deleted",
      );
      return true;
    } catch (e, stackTrace) {
      Logger.error("DeleteNotificationLogic", "Exception: $e\n$stackTrace");
      if (removedNotif.id != -1) {
        updatedList.insert(0, removedNotif);
        onUpdateList(updatedList);
      }
      onError("500", "Failed to delete notification");
      return false;
    } finally {
      LoadingSpinnerLogic.hide();
    }
  }
}
