import 'dart:async';

import 'package:digifloc_mobile_service/components/parts/popUpInfoBox.dart';
import 'package:digifloc_mobile_service/config/appInfo.dart';
import 'package:digifloc_mobile_service/config/config.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class NotificationListUI extends StatelessWidget {
  const NotificationListUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationListLogic()..init(),
      child: Consumer<NotificationListLogic>(
        builder: (context, logic, child) {
          return Stack(
            children: [
              Scaffold(
                appBar: AppBar(
                  backgroundColor: GlobalVar.primaryColor,
                  foregroundColor: Colors.white,
                  title: Text(
                    "Notifikasi",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  centerTitle: true,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => logic._toPondListPage(),
                  ),
                ),
                backgroundColor: GlobalVar.backgroundColor,
                body: const Padding(
                  padding: EdgeInsets.all(16),
                  child: NotificationListUIContent(),
                ),
              ),
              if (GlobalVar.popUpInfoBoxVisible)
                PopUpInfoBoxUI(
                  onClose: () {
                    GlobalVar.popUpInfoBoxVisible = false;
                    logic.safeNotifyListeners();
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class NotificationListUIContent extends StatelessWidget {
  const NotificationListUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<NotificationListLogic>(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ======== Header Info ========
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              label: Text(
                'Jumlah Notifikasi: ${logic.notifications.length} / ${logic.totalData}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
              backgroundColor: GlobalVar.secondaryColor,
            ),
            ElevatedButton(
              onPressed: () => {},
              child: Icon(Icons.clear_all_sharp),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ======== List Notifikasi ========
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.isFetchingNotificationList &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 200) {
                logic.loadMorenotifications();
              }
              return false;
            },
            child:
                logic.notifications.isEmpty && !logic.isFetchingNotificationList
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_none,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada notifikasi ditemukan',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount:
                        logic.notifications.length +
                        (logic.isFetchingNotificationList ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= logic.notifications.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final notif = logic.notifications[index];
                      final createdTs = notif['created_timestamp'] ?? 0;
                      final title = notif['title'] ?? "-";
                      final message = notif['message'] ?? "Tidak ada pesan";
                      final st = notif['st'] ?? "status unknown";
                      final notificationId = notif['id']; // Pastikan ID ada

                      final formattedTime = DateFormat('dd/MM/yyyy HH:mm')
                          .format(
                            DateTime.fromMillisecondsSinceEpoch(
                              createdTs * 1000,
                            ),
                          );

                      // return Dismissible(
                      //   key: Key(notificationId.toString()),
                      //   direction: DismissDirection.startToEnd,
                      //   confirmDismiss: (direction) async {
                      //     final confirm = await showDialog<bool>(
                      //       context: context,
                      //       builder: (ctx) => AlertDialog(
                      //         title: const Text("Hapus Notifikasi"),
                      //         content: const Text(
                      //           "Apakah kamu yakin ingin menghapus notifikasi ini?",
                      //         ),
                      //         actions: [
                      //           TextButton(
                      //             onPressed: () => Navigator.pop(ctx, false),
                      //             child: const Text("Batal"),
                      //           ),
                      //           ElevatedButton(
                      //             onPressed: () => Navigator.pop(ctx, true),
                      //             style: ElevatedButton.styleFrom(
                      //               backgroundColor: Colors.red,
                      //             ),
                      //             child: const Text("Hapus"),
                      //           ),
                      //         ],
                      //       ),
                      //     );
                      //     return confirm ?? false; // Kalau batal, jangan hapus
                      //   },
                      //   onDismissed: (direction) async {

                      //     // Hapus notifikasi dari list supaya widget hilang
                      //     logic.notifications.removeWhere(
                      //       (item) => item["id"] == notificationId,
                      //     );
                      //     logic.safeNotifyListeners();

                      //     // Panggil API delete
                      //     await logic._deleteUserNotification(
                      //       notificationId,
                      //     );

                      //   },
                      //   background: Container(
                      //     color: Colors.red,
                      //     alignment: Alignment.centerLeft,
                      //     padding: const EdgeInsets.only(left: 24),
                      //     child: const Icon(Icons.delete, color: Colors.white),
                      //   ),
                      //   child: Container(
                      //     margin: const EdgeInsets.only(bottom: 12),
                      //     child: Material(
                      //       borderRadius: BorderRadius.circular(14),
                      //       elevation: 2,
                      //       color: Colors.white,
                      //       child: Padding(
                      //         padding: const EdgeInsets.all(16),
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //             Row(
                      //               mainAxisAlignment:
                      //                   MainAxisAlignment.spaceBetween,
                      //               children: [
                      //                 Text(
                      //                   formattedTime,
                      //                   style: theme.textTheme.bodySmall
                      //                       ?.copyWith(
                      //                         color: Colors.grey.shade600,
                      //                         fontWeight: FontWeight.w500,
                      //                       ),
                      //                 ),
                      //                 if (st == 0 || st == 1)
                      //                   Icon(
                      //                     Icons.bookmark_add_rounded,
                      //                     color: GlobalVar.primaryColor,
                      //                     size: 20,
                      //                   ),
                      //               ],
                      //             ),
                      //             const SizedBox(height: 8),
                      //             Text(
                      //               title,
                      //               style: theme.textTheme.titleMedium
                      //                   ?.copyWith(
                      //                     fontWeight: FontWeight.bold,
                      //                     color: Colors.black87,
                      //                   ),
                      //             ),
                      //             const SizedBox(height: 6),
                      //             Text(
                      //               message,
                      //               style: theme.textTheme.bodyMedium?.copyWith(
                      //                 color: Colors.grey.shade800,
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // );

                      return Dismissible(
                        key: Key(notificationId.toString()),
                        direction:
                            DismissDirection.startToEnd, // Swipe ke kanan
                        onDismissed: (direction) async {
                          await logic._deleteUserNotification(notificationId);
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 24),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            borderRadius: BorderRadius.circular(14),
                            elevation: 2,
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formattedTime,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      if (st == 0 || st == 1)
                                        Icon(
                                          Icons.bookmark_add_rounded,
                                          color: GlobalVar.primaryColor,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    message,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class NotificationListLogic extends ChangeNotifier {
  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingNotificationList = false;
  List<Map<String, dynamic>> notifications = [];

  bool _isDeletingNotification = false;

  bool isInitialized = false;
  Timer? _notificationTimer;

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  Future<void> init() async {
    if (isInitialized) return;
    isInitialized = true;

    Logger.debug("NotificationListLogic", "Initializing...");
    await _searchNotificationList();
    _startPoolingNewNotifications();
  }

  void _toPondListPage() {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    } else {
      Logger.debug("_toPondListPage", "Router not initialized");
    }
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  /*===========================================  */

  void resetScroll() {
    notifications.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  Future<void> _searchNotificationList() async {
    resetScroll();
    await loadMorenotifications();
  }

  Future<void> loadMorenotifications() async {
    if (isFetchingNotificationList ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }

    final nextPage = lastFetchedPage + 1;
    final success = await _getNotificationList(nextPage);
    if (success) lastFetchedPage = nextPage;
  }

  Future<bool> _getNotificationList(int pageNumber) async {
    isFetchingNotificationList = true;
    safeNotifyListeners();

    try {
      final params = {"page_number": pageNumber, "page_size": pageSize};
      final response = await RequestHelper.mainProcess(
        processName: "get_user_notification_list",
        params: params,
      );

      Logger.debug("_getNotificationList - response", response);
      final payload = response["payload"];
      final errorCode = payload['error_code'];

      if (payload?["status"] != "success") {
        _handleProcessError(errorCode, "Gagal mengambil data notifikasi");
        return false;
      }

      totalData = payload["total_data"];
      final List newNotificationList = payload["notification_list"] ?? [];

      for (var notif in newNotificationList) {
        if (!notifications.any((d) => d['id'] == notif['id'])) {
          notifications.add(Map<String, dynamic>.from(notif));
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      Logger.debug("_getNotificationList", "Exception: $e");
      _handleProcessError("500", "Gagal mengambil data notifikasi");
      return false;
    } finally {
      isFetchingNotificationList = false;
      safeNotifyListeners();
    }
  }

  // ================== POOLING UNTUK UPDATE DATA BARU ================== //
  void _startPoolingNewNotifications() {
    _notificationTimer?.cancel();

    // Jalankan timer periodic
    _notificationTimer = Timer.periodic(
      Duration(
        milliseconds: (Config.getNotificationListInterval * 1000).round(),
      ),
      (_) async {
        await _updateNotificationListSilently();
      },
    );
  }

  Future<void> _updateNotificationListSilently() async {
    try {
      final params = {"page_number": 1, "page_size": pageSize};
      final response = await RequestHelper.mainProcess(
        processName: "get_user_notification_list",
        params: params,
      );

      final payload = response["payload"];
      if (payload?["status"] != "success") return;

      final List latestNotifications = payload["notification_list"] ?? [];

      // Cari notifikasi baru yang belum ada → tambahkan di atas list
      for (var notif in latestNotifications) {
        final notifMap = Map<String, dynamic>.from(notif);
        final index = notifications.indexWhere(
          (d) => d['id'] == notifMap['id'],
        );

        if (index == -1) {
          // Jika notifikasi baru → tambahkan di awal list
          notifications.insert(0, notifMap);
        } else {
          // Jika notifikasi sudah ada → update field lain, tapi JANGAN ubah 'st'
          final existingNotif = notifications[index];
          notifMap['st'] = existingNotif['st'];
          notifications[index] = notifMap;
        }
      }

      safeNotifyListeners();
    } catch (e) {
      Logger.debug("_updateNotificationListSilently", "Exception: $e");
    }
  }

  Future<bool> _deleteUserNotification(int notificationIdParam) async {
    if (_isDeletingNotification) return false;

    _isDeletingNotification = true;
    safeNotifyListeners();

    // Simpan notifikasi yang mau dihapus untuk fallback kalau API gagal
    final removedNotif = notifications.firstWhere(
      (item) => item["id"] == notificationIdParam,
      orElse: () => {},
    );

    // Hapus sementara dari list agar UI langsung update
    notifications.removeWhere((item) => item["id"] == notificationIdParam);
    safeNotifyListeners();

    try {
      final params = {"notification_id": notificationIdParam};

      final response = await RequestHelper.mainProcess(
        processName: "delete_user_notification_data",
        params: params,
      );

      Logger.debug("_deleteUserNotification", "Sending params: $params");
      Logger.debug("_deleteUserNotification", "Response: $response");

      final errorCode = response["error_code"]?.toString() ?? "500";
      final payload = response["payload"];

      // Jika API gagal
      if (payload == null || payload["status"] != "success") {
        // Kembalikan item ke list
        if (removedNotif.isNotEmpty) {
          notifications.insert(0, removedNotif);
          safeNotifyListeners();
        }
        _handleProcessError(errorCode, "Gagal menghapus notifikasi");
        return false;
      }

      Logger.debug(
        "_deleteUserNotification",
        "Notifikasi dengan ID $notificationIdParam berhasil dihapus",
      );

      return true;
    } catch (e, stackTrace) {
      Logger.error("_deleteUserNotification", "Exception: $e\n$stackTrace");

      // Kalau ada error, kembalikan notifikasi ke list
      if (removedNotif.isNotEmpty) {
        notifications.insert(0, removedNotif);
        safeNotifyListeners();
      }

      _handleProcessError("500", "Gagal menghapus notifikasi");
      return false;
    } finally {
      _isDeletingNotification = false;
      safeNotifyListeners();
    }
  }

  /* ---------------  POP UP INFO BOX --------------------- */

  VoidCallback? _onRefreshUI;

  void setRefreshCallback(VoidCallback callback) {
    _onRefreshUI = callback;
  }

  void _handleProcessError(String code, String message) {
    String title;
    String defaultMsg;
    String status;

    switch (code) {
      case "000":
        title = "Sukses";
        defaultMsg = "Proses berhasil";
        status = "success";
        break;

      case "401":
        title = "Tidak Terotorisasi";
        defaultMsg = "Gagal terotorisasi";
        status = "error";
        break;

      case "403":
        title = "Akses Ditolak";
        defaultMsg = "Anda tidak memiliki akses";
        status = "error";
        break;

      case "400":
        title = "Input Tidak Valid";
        defaultMsg = "Input tidak valid";
        status = "warning";
        break;

      case "500":
        title = "Kesalahan Server";
        defaultMsg = "Terjadi kesalahan pada server";
        status = "error";
        break;

      default:
        title = "Informasi";
        defaultMsg = "Terjadi kesalahan tidak dikenal";
        status = "info";
        break;
    }

    // Panggil popup
    _showProcessPopup(title, message.isNotEmpty ? message : defaultMsg, status);
  }

  /// Fungsi untuk memunculkan popup sesuai status
  void _showProcessPopup(String title, String message, String status) {
    Logger.debug(
      "_showProcessPopup",
      "title: $title | message: $message | status: $status",
    );

    // Update GlobalVar untuk PopUpInfoBox
    GlobalVar.status = status; // success / error / warning / info
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message;
    GlobalVar.popUpInfoBoxVisible = true;

    // Rebuild UI agar popup tampil
    if (_onRefreshUI != null) {
      _onRefreshUI!();
    } else {
      // safeNotifyListeners();
    }
  }
}

/* 

process : get_user_notification_list

params: {
		"page_number" : 1,
		"page_size" : 10,
}


 "payload": {
    "status": "success",
    "notification_list": [
      {
        "id": 101,
        "type": "alert",
        "title": "sensor alert",
        "messagee": "Aerator current below 0 A",
		     "st" : 2 // 0 = pending, 1 = sent, 2 = read
		     "created_timstamp" : 1735684200,
        "read_timestamp": 1735684200,
         "sent_timestamp": 1735684200
      } ...
    ],
    "total_data": 2,
    "total_page": 1
  }*/
