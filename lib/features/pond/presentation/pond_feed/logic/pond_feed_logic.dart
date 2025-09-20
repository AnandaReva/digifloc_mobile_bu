import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:flutter/material.dart';


class PondFeedLogic with ChangeNotifier {
  final className = "[PondFeedLogic]";
  // ================= State =================
  final Map<String, dynamic> currPondData;

  bool _isLoading = false;
  bool _isInitialized = false;
  double? _currentFeedWeight;
  double? _feedCapacity;
  double? _dispenseWeight;

  // ================= Callbacks =================
  final Future<bool> Function(String title, String message) onShowConfirmPopup;
  final void Function(String status, String title, String message) onShowPopupInfo;
  final VoidCallback onNavigateToFeedDispense;

  PondFeedLogic({
    required this.currPondData,
    required this.onShowPopupInfo,
    required this.onShowConfirmPopup,
    required this.onNavigateToFeedDispense,
  });

  // ================= Getters =================
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  double? get currentFeedWeight => _currentFeedWeight;
  double? get feedCapacity => _feedCapacity;
  double? get dispenseWeight => _dispenseWeight;

  // ================ Helper =================
  void _setLoading(bool loading) {
    _isLoading = loading;
    Logger.debug("$className - _setLoading", "STATE CHANGE - isLoading=$_isLoading");
    notifyListeners();
  }

  // ================= Business Logic =================
  Future<void> init() async {
    if (_isInitialized) return;

    Logger.debug("$className - init", "START - Initializing PondFeedLogic");
    _setLoading(true);

    try {
      _currentFeedWeight = (currPondData['current_feed_weight'] ?? 0).toDouble();
      _feedCapacity = (currPondData['feed_capacity_weight'] ?? 0).toDouble();
      _dispenseWeight = (currPondData['dispense_weight'] ?? 0).toDouble();

      _isInitialized = true;

      Logger.debug(
        "$className - init",
        "Feed initialized: currentFeedWeight=$_currentFeedWeight, "
        "feedCapacity=$_feedCapacity, dispenseWeight=$_dispenseWeight",
      );

      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "$className - init",
        "Error initializing feed data: $e\n$stackTrace",
      );
      onShowPopupInfo("error", "Gagal Memuat Data", "Terjadi kesalahan saat memuat data pakan");
    } finally {
      _setLoading(false);
      Logger.debug("$className - init", "END");
    }
  }

  Future<void> dispenseFeed() async {
    Logger.debug("$className - dispenseFeed", "START");
    _setLoading(true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (_currentFeedWeight != null && _dispenseWeight != null) {
        _currentFeedWeight = _currentFeedWeight! - _dispenseWeight!;
        Logger.debug(
          "$className - dispenseFeed",
          "Feed dispensed: $_dispenseWeight kg, remaining: $_currentFeedWeight kg",
        );

        onShowPopupInfo("success", "Berhasil", "Pakan berhasil diberikan");
        notifyListeners();
      }
    } catch (e, stackTrace) {
      Logger.error(
        "$className - dispenseFeed",
        "Error dispensing feed: $e\n$stackTrace",
      );
      onShowPopupInfo("error", "Gagal", "Gagal memberikan pakan");
    } finally {
      _setLoading(false);
      Logger.debug("$className - dispenseFeed", "END");
    }
  }

  Future<void> refreshFeedData() async {
    Logger.debug("$className - refreshFeedData", "START");
    try {
      _currentFeedWeight = (currPondData['current_feed_weight'] ?? 0).toDouble();
      _feedCapacity = (currPondData['feed_capacity_weight'] ?? 0).toDouble();
      _dispenseWeight = (currPondData['dispense_weight'] ?? 0).toDouble();

      Logger.debug(
        "$className - refreshFeedData",
        "Feed data refreshed: currentFeedWeight=$_currentFeedWeight",
      );
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "$className - refreshFeedData",
        "Error refreshing feed data: $e\n$stackTrace",
      );
    }
    Logger.debug("$className - refreshFeedData", "END");
  }

  // 🔹 Optional helper untuk memanggil confirm popup
  Future<bool> confirmDispense() async {
    return await onShowConfirmPopup(
      "Konfirmasi",
      "Apakah Anda yakin ingin memberikan pakan sekarang?",
    );
  }
}
