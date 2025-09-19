import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart';

import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/ui/popup_confirm_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/ui/popup_info_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed/logic/pond_feed_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_cycle.dart/logic/pond_feed_cycle_logic.dart';

import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_cycle.dart/ui/pond_feed_cycle_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/ui/pond_feed_schedule_add_data_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/ui/pond_feed_schedule_list_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/logic/pond_monitoring_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/ui/pond_monitoring_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed/ui/pond_feed_ui.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondDetailUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;
  const PondDetailUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PopupInfoLogic()),
        ChangeNotifierProvider(create: (_) => PopupConfirmLogic()),
        ChangeNotifierProvider(
          create: (_) => PondDetailLogic(),
          builder: (context, child) {
            context.read<PondDetailLogic>().setContext(context);
            return child!;
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final logic = PondFeedLogic(context, currPondData: currPondData);
            logic.init();
            return logic;
          },
        ),
        ChangeNotifierProvider(create: (_) => PondFeedCycleLogic()),
        ChangeNotifierProvider(
          create: (context) {
            final logic = PondMonitoringLogic(
              context,
              currPondData: currPondData,
            );
            logic.init();
            return logic;
          },
        ),
      ],

      child: Consumer<PondDetailLogic>(
        builder: (context, logic, _) {
          final pondName = logic.pondDetailData?.name ?? "-";

          return LoadingSpinnerUi(
            child: Stack(
              children: [
                Consumer<PopupInfoLogic>(
                  builder: (context, popup, _) => PopupInfoUi(),
                ),
                Consumer<PopupConfirmLogic>(
                  builder: (context, popup, _) => PopupConfirmUi(),
                ),
                Scaffold(
                  appBar: AppBar(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    title: Text(
                      pondName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    centerTitle: true,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => logic.toPondList(context),
                    ),
                  ),
                  backgroundColor: AppTheme.backgroundColor,
                  body: Padding(
                    padding: const EdgeInsets.all(16),
                    child: PondDetailUiContent(currPondData: currPondData),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PondDetailUiContent extends StatelessWidget {
  final Map<String, dynamic> currPondData;
  const PondDetailUiContent({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondDetailLogic>(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          /// Feed Section
          PondFeedUi(currPondData: currPondData),
          const SizedBox(height: 10),

          /// Header Jadwal Pakan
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
                      Text(
                        logic.isAddingSchedule
                            ? 'Tambah Jadwal'
                            : 'Jadwal Pakan',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        child: IconButton(
                          icon: logic.isFetchingFeedDetail
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Icon(
                                  logic.isAddingSchedule
                                      ? Icons.arrow_back
                                      : Icons.add,
                                  color: AppTheme.backgroundColor,
                                ),
                          onPressed: logic.isFetchingFeedDetail
                              ? null
                              : logic.toggleScheduleForm,
                          tooltip: logic.isAddingSchedule
                              ? 'Back to Schedule List'
                              : 'Add Schedule',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: logic.isAddingSchedule
                        ? const PondFeedScheduleAddDataUi(
                            key: ValueKey('addForm'),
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
          const PondFeedCycleUi(),
          const SizedBox(height: 10),

          /// Feed Settings Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Pengaturan Pakan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Logger.info(
                    "FeedSettings",
                    "Kalibrasi Berat Pakan clicked",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Kalibrasi Berat Pakan'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () =>
                      Logger.info("FeedSettings", "Tambah Berat Pakan clicked"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Tambah Berat Pakan'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () =>
                      Logger.info("FeedSettings", "Reset Berat Pakan clicked"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Reset Berat Pakan'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
