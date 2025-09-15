import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/ui/popup_info_ui.dart';
import 'package:digifloc_mobile_service/features/feed/ui/feed_ui.dart';
import 'package:digifloc_mobile_service/features/feed_scheedule/ui/feed_schedule_add_data.dart';
import 'package:digifloc_mobile_service/features/feed_scheedule/ui/feed_schedule_list_ui.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondDetailUi extends StatelessWidget {
  final int pondId;
  const PondDetailUi({super.key, required this.pondId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondDetailLogic()..init(pondId),
      child: Consumer<PondDetailLogic>(
        builder: (context, logic, _) {
          final pondName = logic.pondDetailData?.name ?? "-";

          return Scaffold(
            appBar: AppBar(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              title: Text(
                pondName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: logic.toPondListPage,
              ),
            ),
            body: Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: PondDetailUiContent(),
                ),

                // PopUp Info Box
                if (GlobalVar.popUpInfoBoxVisible)
                  PopupInfoUi(
                    onClose: () {
                      GlobalVar.popUpInfoBoxVisible = false;
                      logic.safeNotifyListeners();
                    },
                  ),

                // PopUp Confirmation
                if (GlobalVar.popUpConfirmationBoxVisible)
                  PopUpConfirmationUI(
                    onClose: () {
                      GlobalVar.popUpConfirmationBoxVisible = false;
                      logic.safeNotifyListeners();
                    },
                    onConfirm: () {
                      GlobalVar.onConfirmCallback?.call();
                      GlobalVar.popUpConfirmationBoxVisible = false;
                      logic.safeNotifyListeners();
                    },
                    onCancel: () {
                      GlobalVar.onCancelCallback?.call();
                      GlobalVar.popUpConfirmationBoxVisible = false;
                      logic.safeNotifyListeners();
                    },
                  ),
              ],
            ),
            backgroundColor: Colors.grey[200],
          );
        },
      ),
    );
  }
}

class PondDetailUiContent extends StatelessWidget {
  const PondDetailUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondDetailLogic>(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          /// Feed Section
          const FeedUi(),
          const SizedBox(height: 10),

          /// Header Jadwal Pakan
          Card(
            color: GlobalVar.backgroundColor,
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
                        backgroundColor: GlobalVar.primaryColor,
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
                                  color: GlobalVar.backgroundColor,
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
                        ? const AddScheduleUI(key: ValueKey('addForm'))
                        : const ScheduleListUI(key: ValueKey('listView')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          /// Real-time Monitoring
          if (logic.sensorsThreshold == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            )
          else
            RealTimeMonitoringUI(sensorsThreshold: logic.sensorsThreshold!),
          const SizedBox(height: 10),

          /// Cultivation Cycle Information
          const CycleUI(),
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
                  onPressed: () =>
                      Logger.info("FeedSettings", "Kalibrasi Berat Pakan clicked"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlobalVar.primaryColor,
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
                    backgroundColor: GlobalVar.primaryColor,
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
                    backgroundColor: GlobalVar.primaryColor,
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
