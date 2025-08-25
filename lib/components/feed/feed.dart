import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FeedUi extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<FeedLogic>(
      builder: (context, logic, child) {
        // Jalankan init dengan context, supaya FeedLogic punya akses context
        if (!logic.isInitialized) {
          Future.microtask(() => logic.init(context));
        }
        // Saat masih loading
        if (logic.isLoading) {
          return _buildCard(
            title: 'DigiFeed',
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        // Kalau data kosong
        if (logic.feedDetailData.isEmpty) {
          return _buildCard(
            title: 'DigiFeed',
            child: const Center(child: Text('Data feed belum tersedia')),
          );
        }

        final currentFeedWeight =
            logic.feedDetailData['current_feed_weight'] ?? 0;
        final feedCapacity = logic.feedDetailData['feed_capacity'] ?? '-';
        final isWarning = currentFeedWeight < 10; // threshold, bisa diatur

        return _buildCard(
          title: 'DigiFeed',
          color: GlobalVar.backgroundColor,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.set_meal,
                    color: isWarning ? Colors.red : Colors.blue,
                    size: 50,
                  ),
                  Text(
                    'Estimasi Sisa Pakan',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '$currentFeedWeight kg',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ElevatedButton(
                onPressed: () {
                  Logger.debug("'Berikan Pakan Sekarang' clicked.");
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: GlobalVar.primaryColor,
                  foregroundColor: GlobalVar.backgroundColor,
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text('Berikan Pakan Sekarang'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard({
    required String title,
    String? subtitle,
    Color? color,
    required Widget child,
  }) {
    return Card(
      color: color,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey[600])),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class FeedLogic extends ChangeNotifier {
  bool isLoading = false;
  bool isInitialized = false;
  Map<String, dynamic> feedDetailData = {};

  Future<void> init(BuildContext context) async {
    if (isInitialized) return;
    isInitialized = true;

        Logger.debug("FeedLogic", "Initializing...");
    await _getFeedDetail(context);
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _getFeedDetail(BuildContext context) async {
    try {
      isLoading = true;
      safeNotifyListeners();

      final params = {"pond_id": GlobalVar.currPondId};
      final response = await RequestHelper.mainProcess(
        processName: "get_feed_detail",
        params: params,
      );

      Logger.debug("FeedLogic._getFeedDetail", "params: $params");
      Logger.debug("FeedLogic._getFeedDetail", "response: $response");

      final errorCode = response['error_code'] ?? "500";
      final payload = response['payload'];

      // Kalau error → panggil handleProcessError parent
      if (payload == null || payload["status"] != "success") {
        Provider.of<PondDetailPageLogic>(
          context,
          listen: false,
        ).HandleProcessResponse(errorCode, "gagal mendapatkan detal pakan");

        isLoading = false;
        safeNotifyListeners();
        return;
      }

      // Simpan data jika berhasil
      feedDetailData = Map<String, dynamic>.from(payload['feed_detail'] ?? {});
      Logger.debug("FeedLogic", "feedDetailData: $feedDetailData");

      isLoading = false;
      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.debug("FeedLogic._getFeedDetail", "Exception: $e\n$stackTrace");
      isLoading = false;


      Provider.of<PondDetailPageLogic>(context, listen: false)
    .HandleProcessResponse("500", "Gagal mendapatkan detail pakan");


      safeNotifyListeners();
    }
  }
}
