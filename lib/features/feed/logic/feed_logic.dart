
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/feed/models/feed_model.dart';

import 'package:flutter/material.dart';


import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/feed_repository.dart';

class FeedLogic extends ChangeNotifier {
  final repo = FeedRepository(ApiMainService());

  bool isLoading = false;
  bool isInitialized = false;
  FeedModel? feedDetail;

  void safeNotifyListeners() {
    if (hasListeners) notifyListeners();
  }

  Future<void> init(BuildContext context, int pondId) async {
    if (isInitialized) return;
    isInitialized = true;

    Logger.debug("FeedLogic", "Initializing...");
    await _getFeedDetail(context, pondId);
  }

  Future<void> _getFeedDetail(BuildContext context, int pondId) async {
    try {
      isLoading = true;
      safeNotifyListeners();

      final response = await repo.getFeedDetail(pondId);

      Logger.debug("FeedLogic._getFeedDetail", "pondId: $pondId");
      Logger.debug("FeedLogic._getFeedDetail", "response: $response");

      final payload = response['payload'];
      if (payload == null || payload['status'] != "success") {
        _handleError(context, response['error_code'] ?? "500",
            "Gagal mendapatkan detail pakan");
        return;
      }

      feedDetail =
          FeedModel.fromJson(Map<String, dynamic>.from(payload['feed_detail'] ?? {}));

      Logger.debug("FeedLogic", "feedDetail: $feedDetail");

      isLoading = false;
      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.error("FeedLogic._getFeedDetail", "$e\n$stackTrace");
      _handleError(context, "500", "Gagal mendapatkan detail pakan");
    }
  }

  void _handleError(BuildContext context, String code, String message) {
    isLoading = false;
    safeNotifyListeners();

    if (context.mounted) {
      // Panggil parent / UI untuk menampilkan error
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("$message (code: $code)")));
    }
  }
}
