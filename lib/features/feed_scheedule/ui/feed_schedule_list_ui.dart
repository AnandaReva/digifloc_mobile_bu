
import 'package:digifloc_mobile_service/features/feed_scheedule/logic/feed_schedule_list_logic.dart';
import 'package:digifloc_mobile_service/globalVar.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FeedScheduleListUi extends StatelessWidget {
  const FeedScheduleListUi({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = ScheduleListLogic();
        Future.microtask(() => logic.init(context));
        return logic;
      },
      child: const FeedScheduleListUiContent(),
    );
  }
}

class FeedScheduleListUiContent extends StatelessWidget {
  const FeedScheduleListUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<ScheduleListLogic>(context);
    final theme = Theme.of(context);

    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 8),

            // ===================== Schedule List =====================
            NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (!logic.isFetchingSchedules &&
                    scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                  logic.loadMoreSchedules();
                }
                return false;
              },
              child: logic.schedules.isEmpty && !logic.isFetchingSchedules
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tidak ada jadwal ditemukan',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          logic.schedules.length +
                          (logic.isFetchingSchedules ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= logic.schedules.length) {
                          return const Padding(
                            padding: EdgeInsets.all(5),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final schedule = logic.schedules[index];
                        final scheduleTime = schedule['schedule'] ?? "";
                        final scheduleFeedWeight =
                            schedule['schedule_feed_weight'] ?? 0;
                        final scheduleDescription =
                            schedule['description'] ?? "Tidak ada deskripsi";

                        return Container(
                          // margin: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            borderRadius: BorderRadius.circular(15),

                            // elevation: 2,
                            color: GlobalVar.backgroundColor,
                            child: InkWell(
                              onTap: () {
                                logic.toggleExpanded(schedule['id']);
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // === Baris utama: Jam, deskripsi pendek, feed weight, delete ===
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 70,
                                            alignment: Alignment.center,
                                            child: Text(
                                              scheduleTime,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: GlobalVar
                                                        .secondaryColor,
                                                  ),
                                            ),
                                          ),

                                          // deskripsi pendek saja
                                          if (!logic.isExpanded(
                                            schedule['id'],
                                          )) ...[
                                            Text(
                                              (scheduleDescription.length > 10
                                                  ? "${scheduleDescription.substring(0, 10)}..."
                                                  : scheduleDescription),
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        GlobalVar.textPrimary,
                                                  ),
                                            ),
                                          ],
                                        ],
                                      ),

                                      // === Bagian kanan ===
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Container(
                                            width: 65,
                                            alignment: Alignment.center,
                                            child: Text(
                                              '$scheduleFeedWeight Kg',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        Colors.green.shade800,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.red,
                                            ),
                                            tooltip: 'Hapus jadwal',
                                            onPressed: () {
                                              final pondLogic =
                                                  Provider.of<
                                                    PondDetailPageLogic
                                                  >(context, listen: false);
                                              final scheduleListLogic =
                                                  Provider.of<
                                                    ScheduleListLogic
                                                  >(context, listen: false);

                                              pondLogic.HandleConfirmation(
                                                title: "Hapus Jadwal",
                                                message:
                                                    "Apakah kamu yakin ingin menghapus jadwal ini?",
                                                status: "warning",
                                                onConfirm: () async {
                                                  Logger.info(
                                                    "HandleConfirmation",
                                                    "User menekan KONFIRMASI",
                                                  );
                                                  scheduleListLogic
                                                      .deleteSchedule(
                                                        schedule['id'],
                                                      );
                                                },
                                                onCancel: () {
                                                  Logger.info(
                                                    "HandleConfirmation",
                                                    "User menekan BATAL",
                                                  );
                                                },
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // === Jika expanded, tampilkan deskripsi lengkap di bawah row ===
                                  if (logic.isExpanded(schedule['id'])) ...[
                                    SizedBox(height: 5),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                      ), // biar rata setelah jam
                                      child: Text(
                                        scheduleDescription,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: GlobalVar.textPrimary,
                                            ),
                                      ),
                                    ),
                                  ],

                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: GlobalVar.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ],
    );
  }
}
