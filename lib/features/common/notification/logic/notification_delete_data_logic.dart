import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/user_notification_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/notification/model/notification_list_model.dart';

class NotificationDeleteDataLogic {
  final UserNotificationRepository repo = UserNotificationRepository(ApiMainService());

  Future<bool> deleteUserNotification({
    required int notificationId,
    required List<NotificationListModel> notifications,
    required Function(List<NotificationListModel>) onUpdateList,
    required Function(String code, String message) onError,
    required Function(int newTotalData) onUpdateTotalData,
    required int totalData,
  }) async {
    LoadingSpinnerLogic.show();

    // simpan sementara notifikasi yang akan dihapus
    final removedNotif = notifications.firstWhere(
      (item) => item.id == notificationId,
      orElse: () => NotificationListModel(id: -1, title: "", message: ""),
    );

    // hapus dulu dari UI biar responsif
    final updatedList = List<NotificationListModel>.from(notifications)
      ..removeWhere((item) => item.id == notificationId);

    onUpdateList(updatedList);

    try {
      final response = await repo.deleteUserNotification(notificationId);

      if (response["success"] != true) {
        // rollback kalau gagal
        if (removedNotif.id != -1) {
          updatedList.insert(0, removedNotif);
          onUpdateList(updatedList);
        }
        onError(response["error_code"]?.toString() ?? "500",
            response["error_message"] ?? "Gagal menghapus notifikasi");
        return false;
      }

      final payload = response["payload"];
      if (payload == null || payload["status"] != "success") {
        if (removedNotif.id != -1) {
          updatedList.insert(0, removedNotif);
          onUpdateList(updatedList);
        }
        onError("500", "Gagal menghapus notifikasi");
        return false;
      }

      final newTotal = totalData - 1;
      onUpdateTotalData(newTotal);

      Logger.debug("DeleteNotificationLogic",
          "Notifikasi dengan ID $notificationId berhasil dihapus");
      return true;
    } catch (e, stackTrace) {
      Logger.error("DeleteNotificationLogic", "Exception: $e\n$stackTrace");
      if (removedNotif.id != -1) {
        updatedList.insert(0, removedNotif);
        onUpdateList(updatedList);
      }
      onError("500", "Gagal menghapus notifikasi");
      return false;
    } finally {
      LoadingSpinnerLogic.hide();
    }
  }
}
