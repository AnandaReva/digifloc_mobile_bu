import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_activity/logic/pond_activity_list_logic.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PondActivityListUI extends StatelessWidget {
  const PondActivityListUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = PondActivityListLogic();
        Future.microtask(() => logic.init(context));
        return logic;
      },
      child: const PondActivityListUIContent(),
    );
  }
}

class PondActivityListUIContent extends StatelessWidget {
  const PondActivityListUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondActivityListLogic>(context);
    final theme = Theme.of(context);

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PondActivityListView(
              key: const ValueKey('listView'),
              logic: logic,
              theme: theme,
            ),
          ],
        ),
      ],
    );
  }
}

class _PondActivityListView extends StatelessWidget {
  const _PondActivityListView({
    super.key,
    required this.logic,
    required this.theme,
  });

  final PondActivityListLogic logic;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Info
        // Header Info
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              color: Colors.transparent,
              child: Chip(
                label: Text(
                  'Jumlah data: ${logic.state.pondActivities.length} / ${logic.state.totalData}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                backgroundColor: AppTheme.secondaryColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // List
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height,
          ),
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.state.isFetchingPondActivities &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 200) {
                logic.loadMorePondActivities();
              }
              return false;
            },
            child:
                logic.state.pondActivities.isEmpty &&
                    !logic.state.isFetchingPondActivities
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_activity,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada aktivitas perangkat ditemukan',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount:
                        logic.state.pondActivities.length +
                        (logic.state.isFetchingPondActivities ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= logic.state.pondActivities.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final pondActivity = logic.state.pondActivities[index];

                      final timestamp = pondActivity.timestamp ?? 0;
                      final activity = pondActivity.activity ?? "-";
                      final description =
                          pondActivity.description ?? "Tidak ada deskripsi";
                      final actor = pondActivity.actorFullName ?? "Sistem";

                      final displayActivity =
                          logic.activityToLocalConversion[activity] ?? activity;

                      final formattedTime = DateFormat('dd/MM/yyyy HH:mm')
                          .format(
                            DateTime.fromMillisecondsSinceEpoch(
                              (timestamp is int ? timestamp : 0) * 1000,
                            ),
                          );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          borderRadius: BorderRadius.circular(14),
                          elevation: 2,
                          color: Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              // TODO: bisa munculin modal detail kalau perlu
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // === Row Atas: Activity di Kiri, Timestamp di Kanan ===
                                  // === Row Atas: Activity di Kiri, Timestamp di Kanan ===
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Material(
                                        color: Colors
                                            .transparent, // ✅ Tambahkan Material
                                        child: Chip(
                                          label: Text(
                                            displayActivity,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          backgroundColor: activity == "update"
                                              ? Colors.orange
                                              : activity == "connect"
                                              ? Colors.green
                                              : activity == "disconnect"
                                              ? Colors.red
                                              : Colors.blueGrey,
                                        ),
                                      ),
                                      Text(
                                        formattedTime,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: Colors.grey.shade600,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),
                                  Text(
                                    "Oleh: $actor",
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    description,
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
