import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_schedule/logic/pond_feed_schedule_list_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedScheduleListUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;
  const PondFeedScheduleListUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = PondFeedScheduleListLogic(
          currPondData,
          context.read<PopupInfoLogic>(),
          context.read<PopupConfirmLogic>(),
        );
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
    final logic = context.watch<PondFeedScheduleListLogic>();
    final state = logic.state;
    final theme = Theme.of(context);

    return Stack(
      children: [
        const Text(
          "Jadwal pemberian pakan",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        Column(
          children: [
            const SizedBox(height: 10),
            // const SizedBox(height: 8),

            // ===================== Schedule List =====================
            
            NotificationListener<ScrollNotification>(
              // onNotification: (scrollInfo) {
              //   if (!state.isFetchingSchedules &&
              //       scrollInfo.metrics.pixels >=
              //           scrollInfo.metrics.maxScrollExtent - 200) {
              //     logic.loadMoreSchedules();
              //   }
              //   return false;
              // },
              child: state.schedules.isEmpty && !state.isFetchingSchedules
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tidak ada jadwal ditemukan',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.grey,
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
                        final scheduleTime = schedule.schedule;
                        final scheduleFeedWeight = schedule.scheduleFeedWeight;
                        final scheduleDescription = schedule.description;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 8,
                          ),
                          color: AppTheme.backgroundColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () {
                              logic.toggleExpanded(schedule.id);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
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
                                          if (!logic.isExpanded(schedule.id))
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
                                                    color:
                                                        const Color.fromARGB(255, 6, 165, 72),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: AppTheme.dangerColor,
                                            ),
                                            tooltip: 'Hapus jadwal',
                                            onPressed: () {
                                              logic.deleteSchedule(
                                                context,
                                                schedule.id,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // === expanded desc ===
                                  if (logic.isExpanded(schedule.id)) ...[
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
