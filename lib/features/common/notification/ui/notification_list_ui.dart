import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/loading_spinner/loadingSpinner.dart';
import 'package:digifloc_mobile_service/features/common/notification/logic/notification_list_logic.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/ui/popup_info_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class NotificationListUi extends StatelessWidget {
  const NotificationListUi({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => NotificationListLogic()..init(),
          child: Consumer<NotificationListLogic>(
            builder: (context, logic, child) {
              return LoadingSpinnerUI(
                child: Stack(
                  children: [
                    Consumer<PopupInfoLogic>(
                      builder: (context, popup, _) {
                        return PopupInfoUi(
                          model: popup.popupInfo,
                          property: popup.getProperty(),
                          onClose: popup.hide,
                        );
                      },
                    ),
                    Scaffold(
                      appBar: AppBar(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        title: Text(
                          "Notifikasi",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        centerTitle: true,
                        leading: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => logic.toPondListPage(),
                        ),
                      ),
                      backgroundColor: AppTheme.backgroundColor,
                      body: const Padding(
                        padding: EdgeInsets.all(16),
                        child: NotificationListUIContent(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        ChangeNotifierProvider(create: (_) => PopupInfoLogic()),
      ],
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
              backgroundColor: AppTheme.secondaryColor,
            ),
            ElevatedButton(
              onPressed: () => {}, // nanti bisa dipakai untuk clear all
              child: const Icon(Icons.clear_all_sharp),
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
                      final createdAt = notif.createdAt != null
                          ? DateFormat('dd/MM/yyyy HH:mm').format(
                              DateTime.fromMillisecondsSinceEpoch(
                                (notif.createdAt! * 1000) as int,
                              ),
                            )
                          : "-";

                      return Dismissible(
                        key: Key(notif.id.toString()),
                        direction: DismissDirection.startToEnd,
                        onDismissed: (_) async {
                          await logic.deleteUserNotification(notif.id);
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
                                        createdAt,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      if (notif.status == 0 ||
                                          notif.status == 1)
                                        Icon(
                                          Icons.bookmark_add_rounded,
                                          color: AppTheme.primaryColor,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    notif.title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    notif.message,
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
