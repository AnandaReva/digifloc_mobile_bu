import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_cycle_model.dart';
import 'package:flutter/material.dart';

class PondFeedCycleLogic extends ChangeNotifier {
  PondFeedCycleModel? cycle;
  bool isLoading = false;

  /// Fetch data cycle dari API (sementara simulasi)
  Future<void> fetchCycleData() async {
    try {
      isLoading = true;
      notifyListeners();

      await Future.delayed(const Duration(seconds: 1));

      cycle = PondFeedCycleModel(
        startDate: DateTime(2025, 8, 1),
        endDate: DateTime(2025, 9, 15),
      );

      Logger.debug("FeedCycleLogic", "Data cycle berhasil diambil");
    } catch (e) {
      Logger.error("FeedCycleLogic", "Gagal fetch data cycle: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Mengecek apakah cycle sudah dimulai
  bool get isCycleStarted => cycle?.startDate != null;

  /// Format tanggal mulai
  String get startDateFormatted {
    if (cycle?.startDate == null) return '-';
    final date = cycle!.startDate!;
    return "${date.day}-${date.month}-${date.year}";
  }

  /// Format tanggal selesai
  String get endDateFormatted {
    if (cycle?.endDate == null) return '-';
    final date = cycle!.endDate!;
    return "${date.day}-${date.month}-${date.year}";
  }

  /// Hitung hari berjalan
  int get currentDay {
    if (cycle?.startDate == null) return 0;
    return DateTime.now().difference(cycle!.startDate!).inDays + 1;
  }

  /// Hitung total hari
  int get totalDay {
    if (cycle?.startDate == null || cycle?.endDate == null) return 0;
    return cycle!.endDate!.difference(cycle!.startDate!).inDays + 1;
  }

  /// Start cycle (API simulasi)
  Future<void> startCycle() async {
    Logger.debug("FeedCycleLogic", "Start cycle clicked");
    await fetchCycleData();
  }

  /// Stop cycle (API simulasi)
  Future<void> stopCycle() async {
    Logger.debug("FeedCycleLogic", "Stop cycle clicked");
    cycle = null;
    notifyListeners();
  }
}
