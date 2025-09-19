import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/notification/logic/notification_list_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/ui/popup_confirm_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/ui/popup_info_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class NotificationListUi extends StatelessWidget {
  const NotificationListUi({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PopupInfoLogic()),
        ChangeNotifierProvider(create: (_) => PopupConfirmLogic()),
      ],
      child: Builder(
        builder: (context) {
          final popupInfoLogic = Provider.of<PopupInfoLogic>(context);
          
          return ChangeNotifierProvider(
            create: (_) => NotificationListLogic(
              onNavigateToPondList: () {
                // Navigate using GoRouter or Navigator
                Navigator.of(context).pop();
                // Or: GoRouter.of(context).pop('/pond-list');
              },
              onShowPopup: (status, title, message) {
                popupInfoLogic.show(status: status, title: title, message: message);
              },
            )..init(),
            child: Consumer<NotificationListLogic>(
              builder: (context, logic, child) {
                return LoadingSpinnerUi(
                  child: Stack(
                    children: [
                      Scaffold(
                        appBar: AppBar(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          title: const Text(
                            "Notifikasi",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          centerTitle: true,
                          leading: IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => logic.toPondList(),
                          ),
                        ),
                        backgroundColor: AppTheme.backgroundColor,
                        body: const Padding(
                          padding: EdgeInsets.all(16),
                          child: NotificationListUIContent(),
                        ),
                      ),
                      Consumer<PopupInfoLogic>(
                        builder: (context, popup, _) => PopupInfoUi(),
                      ),
                      Consumer<PopupConfirmLogic>(
                        builder: (context, popup, _) => PopupConfirmUi(),
                      ),
                    ],
                  ),
                );
              },
            ),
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

    final notifications = logic.state.notifications;
    final totalData = logic.state.totalData;
    final isFetching = logic.state.isFetchingNotifications;
    final lastFetchedPage = logic.state.lastFetchedPage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ======== Header Info ========
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              label: Text(
                'Total: $totalData',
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
              if (!isFetching &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 200) {
                logic.loadMoreNotifications();
              }
              return false;
            },
            child: notifications.isEmpty && !isFetching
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
                    itemCount: notifications.length + (isFetching ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= notifications.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final notif = notifications[index];
                      final createdAtMillis = int.tryParse(
                        notif.timestamp?.toString() ?? "",
                      );
                      final createdAt = createdAtMillis != null
                          ? DateFormat('dd/MM/yyyy HH:mm').format(
                              DateTime.fromMillisecondsSinceEpoch(
                                createdAtMillis * 1000,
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