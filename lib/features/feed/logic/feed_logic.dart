import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/feed/models/feed_model.dart';

import 'package:flutter/material.dart';

class FeedLogic extends ChangeNotifier {
  final BuildContext context;
  final Map<String, dynamic> currPondData;



  bool isLoading = false;
  bool isInitialized = false;
  FeedModel? feedDetail;

  FeedLogic(this.context, {required this.currPondData});

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  /// Inisialisasi logic
  Future<void> init() async {
    if (isInitialized) return;
    isInitialized = true;

    Logger.debug("FeedLogic", "Initializing...");

    // Ambil data feed dari currPondData langsung
    final feedJson = currPondData['feed'] ?? {};
    feedDetail = FeedModel.fromJson(Map<String, dynamic>.from(feedJson));

    Logger.debug("FeedLogic", "feedDetail initialized from currPondData: $feedDetail");

    safeNotifyListeners();
  }


  // Future<void> _getFeedDetail(BuildContext context, int pondId) async {
  //   try {
  //     isLoading = true;
  //     safeNotifyListeners();

  //     final api = ApiMainService();
  //     final repo = FeedRepository(api);

  //     final response = await repo.getFeedDetail(pondId);

  //     Logger.debug("FeedLogic._getFeedDetail", "pondId: $pondId");
  //     Logger.debug("FeedLogic._getFeedDetail", "response: $response");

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

  //     Logger.debug("FeedLogic", "feedDetail: $feedDetail");

  //     isLoading = false;
  //     safeNotifyListeners();
  //   } catch (e, stackTrace) {
  //     Logger.error("FeedLogic._getFeedDetail", "$e\n$stackTrace");
  //     _handleError(context, "500", "Gagal mendapatkan detail pakan");
  //   }
  // }

  
}
