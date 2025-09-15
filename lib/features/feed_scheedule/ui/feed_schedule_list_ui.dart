import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/feed_scheedule/logic/feed_schedule_list_logic.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/logic/pond_detail_logic.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FeedScheduleListUi extends StatelessWidget {
  const FeedScheduleListUi({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = FeedScheduleListLogic();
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
    final logic = Provider.of<FeedScheduleListLogic>(context);
    final state = logic.state; 
    final theme = Theme.of(context);

    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 8),

            // ===================== Schedule List =====================
            NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (!state.isFetchingSchedules &&
                    scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                  logic.loadMoreSchedules();
                }
                return false;
              },
              child: state.schedules.isEmpty && !state.isFetchingSchedules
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
                          state.schedules.length +
                          (state.isFetchingSchedules ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.schedules.length) {
                          return const Padding(
                            padding: EdgeInsets.all(5),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final schedule = state.schedules[index];
                        final scheduleTime = schedule.schedule ?? "";
                        final scheduleFeedWeight =
                            schedule.scheduleFeedWeight ?? 0;
                        final scheduleDescription =
                            schedule.description ?? "Tidak ada deskripsi";

                        return Material(
                          borderRadius: BorderRadius.circular(15),
                          color: AppTheme.backgroundColor,
                          child: InkWell(
                            onTap: () {
                              logic.toggleExpanded(schedule.id ?? 0);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // === Row utama ===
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
                                                  color:
                                                      AppTheme.secondaryColor,
                                                ),
                                          ),
                                        ),
                                        if (!logic.isExpanded(schedule.id ?? 0))
                                          Text(
                                            (scheduleDescription.length > 10
                                                ? "${scheduleDescription.substring(0, 10)}..."
                                                : scheduleDescription),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: AppTheme.textPrimary,
                                                ),
                                          ),
                                      ],
                                    ),

                                    // === bagian kanan ===
                                    Row(
                                      children: [
                                        Container(
                                          width: 65,
                                          alignment: Alignment.center,
                                          child: Text(
                                            '$scheduleFeedWeight Kg',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: Colors.green.shade800,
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
                                                Provider.of<PondDetailLogic>(
                                                  context,
                                                  listen: false,
                                                );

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
                                                logic.deleteSchedule(
                                                  schedule.id ?? 0,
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

                                // === expanded desc ===
                                if (logic.isExpanded(schedule.id ?? 0)) ...[
                                  const SizedBox(height: 5),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10),
                                    child: Text(
                                      scheduleDescription,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: AppTheme.textPrimary,
                                          ),
                                    ),
                                  ),
                                ],

                                const Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: AppTheme.textSecondary,
                                ),
                              ],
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
