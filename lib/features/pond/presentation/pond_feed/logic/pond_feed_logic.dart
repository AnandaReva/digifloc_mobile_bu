import 'package:digifloc_mobile_service/core/utils/logger.dart';

import 'package:flutter/material.dart';

class PondFeedLogic extends ChangeNotifier {
  final BuildContext context;
  final Map<String, dynamic> currPondData;

  bool isLoading = false;
  bool isInitialized = false;

  // Langsung pakai field feed dari PondModel
  double? currentFeedWeight;
  double? feedCapacity;
  double? dispenseWeight;

  PondFeedLogic(this.context, {required this.currPondData});

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  /// Inisialisasi logic
  Future<void> init() async {
    if (isInitialized) return;
    isInitialized = true;

    Logger.debug("PondFeedLogic", "Initializing...");

    // Ambil data feed langsung dari currPondData
    currentFeedWeight = (currPondData['current_feed_weight'] ?? 0).toDouble();
    feedCapacity = (currPondData['feed_capacity_weight'] ?? 0).toDouble();
    dispenseWeight = (currPondData['dispense_weight'] ?? 0).toDouble();

    Logger.debug(
      "PondFeedLogic",
      "Feed initialized: currentFeedWeight=$currentFeedWeight, "
      "feedCapacity=$feedCapacity, dispenseWeight=$dispenseWeight",
    );

    safeNotifyListeners();
  }

  // Future<void> _getFeedDetail(BuildContext context, int pondId) async {
  //   try {
  //     isLoading = true;
  //     safeNotifyListeners();

  //     final api = ApiMainService();
  //     final repo = FeedRepository(api);

  //     final response = await repo.getFeedDetail(pondId);

  //     Logger.debug("PondFeedLogic._getFeedDetail", "pondId: $pondId");
  //     Logger.debug("PondFeedLogic._getFeedDetail", "response: $response");

  //     final payload = response['payload'];
  //     if (payload == null || payload['status'] != "success") {
  //       _handleError(
  //         context,
  //         response['error_code'] ?? "500",
  //         "Gagal mendapatkan detail pakan",
  //       );
  //       return;
  //     }

  //     feedDetail = FeedDetailModel.fromJson(
  //       Map<String, dynamic>.from(payload['feed_detail'] ?? {}),
  //     );

  //     Logger.debug("PondFeedLogic", "feedDetail: $feedDetail");

  //     isLoading = false;
  //     safeNotifyListeners();
  //   } catch (e, stackTrace) {
  //     Logger.error("PondFeedLogic._getFeedDetail", "$e\n$stackTrace");
  //     _handleError(context, "500", "Gagal mendapatkan detail pakan");
  //   }
  // }

  
}
