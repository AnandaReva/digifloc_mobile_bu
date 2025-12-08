import 'dart:convert';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';

import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed/ui/pond_feed_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_cycle.dart/ui/pond_feed_cycle_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_schedule/ui/pond_feed_schedule_add_data_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_schedule/ui/pond_feed_schedule_list_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/ui/pond_monitoring_ui.dart';

import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/ui/pond_feed_settings_ui.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PondDetailUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondDetailUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    final pond = PondModel.fromJson(currPondData);

    return ChangeNotifierProvider(
      create: (_) => PondDetailLogic(
        context.read<PopupInfoLogic>(), // ✅ ambil dari root
        onNavigateToPondList: () => context.go('/pond-list'),
      ),
      child: Consumer<PondDetailLogic>(
        builder: (context, logic, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            logic.init(pond.id);
          });

          final pondName = logic.pondDetailData?.name ?? pond.name;

          return Scaffold(
            appBar: AppBar(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: AppTheme.backgroundColor,
              title: Text(
                pondName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: logic.toPondList,
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.list_alt_outlined),
                  tooltip: "Aktivitas Kolam",
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible: true,
                      builder: (ctx) {
                        return Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          insetPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 24,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Pilih Menu",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                    Icons.history,
                                    color: AppTheme.primaryColor,
                                  ),
                                  title: const Text("Aktivitas"),
                                  onTap: () {
                                    Navigator.pop(ctx);

                                    context.push(
                                      '/pond-activity?currPondData=${Uri.encodeComponent(jsonEncode(currPondData))}',
                                    );
                                  },
                                ),
                                // ListTile(
                                //   contentPadding: EdgeInsets.zero,
                                //   leading: const Icon(
                                //     Icons.note_alt_outlined,
                                //     color: AppTheme.primaryColor,
                                //   ),
                                //   title: const Text("Catatan"),
                                //   onTap: () {
                                //     Navigator.pop(ctx);
                                //     // logic.toPondNoteList(context);
                                //   },
                                // ),
                                // ListTile(
                                //   contentPadding: EdgeInsets.zero,
                                //   leading: const Icon(
                                //     Icons.dataset_outlined,
                                //     color: AppTheme.primaryColor,
                                //   ),
                                //   title: const Text("Data"),
                                //   onTap: () {
                                //     Navigator.pop(ctx);
                                //     // logic.toPondData(context);
                                //   },
                                // ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),

            backgroundColor: AppTheme.backgroundColor,
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: PondDetailUiContent(currPondData: currPondData),
            ),
          );
        },
      ),
    );
  }
}

/// PondDetailUiContent
class PondDetailUiContent extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondDetailUiContent({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    // ✅ Ambil logic langsung dari Provider
    final logic = context.watch<PondDetailLogic>();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PondFeedUi(currPondData: currPondData),
          const SizedBox(height: 10),

          /// Schedule Section
          Card(
            color: AppTheme.backgroundColor,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Jadwal pakan",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: logic.toggleScheduleForm,
                        icon: Icon(
                          logic.isAddingSchedule ? Icons.close : Icons.add,
                          color: AppTheme.primaryColor,
                        ),
                        label: Text(
                          logic.isAddingSchedule
                              ? "Tutup Form"
                              : "Tambah Jadwal",
                          style: TextStyle(color: AppTheme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: logic.isAddingSchedule
                        ? PondFeedScheduleAddDataUi(
                            key: const ValueKey('addForm'),
                            onNavigateBack: logic
                                .resetScheduleForm, // ✅ gunakan fungsi logic
                            /*  onRefreshSchedules: () {
                              final listLogic = context
                                  .read<PondFeedScheduleListLogic>();
                              listLogic
                                  .getScheduleList(); // 🔥 panggil refresh list
                            }, */
                            currPondData: currPondData,
                          )
                        : PondFeedScheduleListUi(
                            key: const ValueKey('listView'),
                            currPondData: currPondData,
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          /// Real-time Monitoring
          PondMonitoringUi(currPondData: currPondData),
          const SizedBox(height: 10),

          /// Cultivation Cycle Information
          PondFeedCycleUi(currPondData: currPondData),

          /// Feed Settings
          PondFeedSettingsUi(currPondData: currPondData),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
