import 'dart:async';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed/ui/pond_feed_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_cycle.dart/ui/pond_feed_cycle_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/ui/pond_feed_schedule_add_data_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_scheedule/ui/pond_feed_schedule_list_ui.dart';

import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/ui/pond_monitoring_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PondDetailUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondDetailUi({super.key, required this.currPondData});

  // 🔹 Fungsi untuk menampilkan popup confirm
  Future<bool> showConfirmPopup({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = "Ya",
    String cancelText = "Tidak",
  }) {
    final completer = Completer<bool>();
    final popupLogic = context.read<PopupConfirmLogic>();

    popupLogic.show(
      title: title,
      message: message,
      confirmText: confirmText,
      onConfirm: () => completer.complete(true),
      onCancel: () => completer.complete(false),
    );

    return completer.future;
  }

  // 🔹 Fungsi untuk menampilkan popup info
  void showPopupInfo({
    required BuildContext context,
    required String status,
    required String title,
    required String message,
  }) {
    context.read<PopupInfoLogic>().show(
      status: status,
      title: title,
      message: message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pond = PondModel.fromJson(currPondData);

    return ChangeNotifierProvider(
      // hanya provider lokal yang spesifik untuk pond, popup TIDAK perlu lagi
      create: (_) => PondDetailLogic(
        onNavigateToPondList: () => context.go('/pond-list'),
        onShowPopupInfo: (status, title, message) => showPopupInfo(
          context: context,
          status: status,
          title: title,
          message: message,
        ),
        onShowConfirmPopup:
            (title, message, {confirmText = "Ya", cancelText = "Tidak"}) =>
                showConfirmPopup(
                  context: context,
                  title: title,
                  message: message,
                  confirmText: confirmText,
                  cancelText: cancelText,
                ),
      ),
      child: Consumer<PondDetailLogic>(
        builder: (context, logic, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            logic.initPondDetail(pond.id);
          });

          final pondName = logic.pondDetailData?.name ?? pond.name;

          return LoadingSpinnerUi(
            child: Scaffold(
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
                  onPressed: logic.toPondList,
                ),
              ),
              backgroundColor: AppTheme.backgroundColor,
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: PondDetailUiContent(currPondData: currPondData),
              ),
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
                  // ... sama seperti sebelumnya
                  // AnimatedSwitcher(
                  //   duration: const Duration(milliseconds: 300),
                  //   child: logic.isAddingSchedule
                  //       ? PondFeedScheduleAddDataUi(
                  //           key: const ValueKey('addForm'),
                  //           pondModel: null,
                  //           onNavigateBack: () {},
                  //           onRefreshSchedules: () {},
                  //           popupInfoLogic: popupInfoLogic, // ✅ dari root
                  //           popupConfirmLogic: popupConfirmLogic, // ✅ dari root
                  //         )
                  //       : PondFeedScheduleListUi(
                  //           key: const ValueKey('listView'),
                  //           currPondData: currPondData,
                  //           popupInfoLogic: popupInfoLogic,
                  //           popupConfirmLogic: popupConfirmLogic,
                  //         ),
                  // ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          /// Real-time Monitoring
          // PondMonitoringUi(
          //   currPondData: currPondData,
          //   popupInfoLogic: popupInfoLogic,
          //   loadingSpinnerLogic: loadingSpinnerLogic,
          //   onReconnectRequired: () => context.go('/login'),
          //   popupConfirmLogic: popupConfirmLogic,
          // ),
          const SizedBox(height: 10),

          /// Cultivation Cycle Information
          // PondFeedCycleUi(
          //   popupInfoLogic: popupInfoLogic,
          //   popupConfirmLogic: popupConfirmLogic,
          // ),
        ],
      ),
    );
  }
}
