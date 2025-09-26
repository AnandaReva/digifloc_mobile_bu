import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_activity/logic/pond_activity_list_logic.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PondActivityListUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;
  const PondActivityListUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final logic = PondActivityListLogic(
          currPondData,
          context.read<PopupInfoLogic>(),
          context.read<PopupConfirmLogic>(),
          onNavigateToPondDetail: () {
            Navigator.of(context).pop();
          },
        );
        Future.microtask(() => logic.init());
        return logic;
      },
      child: PondActivityListUIContent(currPondData: currPondData),
    );
  }
}

class PondActivityListUIContent extends StatelessWidget {
  final Map<String, dynamic> currPondData;
  const PondActivityListUIContent({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<PondActivityListLogic>();

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.backgroundColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Aktivitas ${currPondData['name'] ?? ""}", // dinamis
          style: const TextStyle(
            color: AppTheme.backgroundColor,
            fontWeight: FontWeight.bold,
            fontSize: 16, // 👉 kecilin ukuran teks (default biasanya 20)
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====== Filter Row ======
            Row(
              children: [
                // Dropdown "Semua"
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: logic.state.activityType,
                    icon: const Icon(
                      Icons.expand_more,
                      color: AppTheme.textPrimary,
                    ),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppTheme.textPrimary,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppTheme.textPrimary,
                          width: 1.0,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                      fontFamily: 'Poppins',
                    ),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('Semua')),
                      DropdownMenuItem(
                        value: 'register',
                        child: Text('Pendaftaran'),
                      ),
                      DropdownMenuItem(
                        value: 'update',
                        child: Text('Pembaruan'),
                      ),
                      DropdownMenuItem(
                        value: 'connect',
                        child: Text('Terhubung'),
                      ),
                      DropdownMenuItem(
                        value: 'disconnect',
                        child: Text('Terputus'),
                      ),
                      DropdownMenuItem(
                        value: 'delete_feed_schedule',
                        child: Text('Hapus jadwal'),
                      ),
                      DropdownMenuItem(
                        value: 'add_feed_schedule',
                        child: Text('Menambahkan jadwal'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) logic.updateActivityType(val);
                    },
                  ),
                ),

                const SizedBox(width: 8),

                // Sort Asc/Desc
                IconButton(
                  onPressed: () => logic.updateSortType(
                    logic.state.sortType == 'asc' ? 'desc' : 'asc',
                  ),
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      logic.state.sortType == 'asc'
                          ? Icons.arrow_upward_sharp
                          : Icons.arrow_downward_sharp,
                      color: AppTheme.primaryColor,
                      size: 18,
                    ),
                  ),
                  tooltip: 'Urutan: ${logic.state.sortType.toUpperCase()}',
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ====== List ======
            Expanded(
              child: _PondActivityListView(
                key: const ValueKey('listView'),
                logic: logic,
                theme: theme,
              ),
            ),
          ],
        ),
      ),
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
        // ---------- Header Info ----------
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              color: Colors.transparent,
              child: Chip(
                label: Text(
                  'Jumlah data: ${logic.state.pondActivities.length} / ${logic.state.totalData}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.backgroundColor,
                  ),
                ),
                backgroundColor: AppTheme.secondaryColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ---------- List ----------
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
                          color: AppTheme.nonActiveColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada aktivitas perangkat ditemukan',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textSecondary,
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
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              // bisa munculkan detail popup di sini
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // === Icon kiri ===
                                  Icon(
                                    activity == "update"
                                        ? Icons.edit
                                        : activity == "connect"
                                        ? Icons.wifi
                                        : activity == "disconnect"
                                        ? Icons.wifi_off
                                        : activity == "delete_feed_schedule"
                                        ? Icons.delete
                                        : activity == "add_feed_schedule"
                                        ? Icons.add_circle
                                        : Icons.event_note,
                                    color: activity == "update"
                                        ? AppTheme.warningColor
                                        : activity == "connect"
                                        ? AppTheme.successColor
                                        : activity == "disconnect"
                                        ? AppTheme.dangerColor
                                        : AppTheme.primaryColor,
                                    size: 32,
                                  ),

                                  const SizedBox(width: 12),

                                  // === Info kanan ===
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Judul
                                        Text(
                                          displayActivity,
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.textPrimary,
                                              ),
                                        ),
                                        const SizedBox(height: 4),

                                        // Deskripsi
                                        Text(
                                          description,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: AppTheme.textPrimary,
                                              ),
                                        ),
                                        const SizedBox(height: 4),

                                        // Actor
                                        Text(
                                          "Oleh: $actor",
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: AppTheme.textSecondary,
                                                fontStyle: FontStyle.italic,
                                              ),
                                        ),

                                        const SizedBox(height: 6),

                                        // Timestamp di pojok kanan bawah
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: Text(
                                            formattedTime,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: AppTheme.textSecondary,
                                                  fontSize: 12,
                                                ),
                                          ),
                                        ),
                                      ],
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
