
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_cycle_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';


class PondFeedCycleLogic with ChangeNotifier {
  // ================= State =================
  PondFeedCycleModel? _cycle;
  bool _isLoading = false;
  bool _isInitialized = false;

  // ================= Callbacks =================
  final void Function(String status, String title, String message) onShowPopupInfo;

  PondFeedCycleLogic({
    required this.onShowPopupInfo,
  });

  // ================= Getters =================
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  PondFeedCycleModel? get cycle => _cycle;
  
  bool get isCycleStarted => _cycle?.startDate != null;

  String get startDateFormatted {
    if (_cycle?.startDate == null) return '-';
    final date = _cycle!.startDate!;
    return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";
  }

  String get endDateFormatted {
    if (_cycle?.endDate == null) return '-';
    final date = _cycle!.endDate!;
    return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";
  }

  int get currentDay {
    if (_cycle?.startDate == null) return 0;
    return DateTime.now().difference(_cycle!.startDate!).inDays + 1;
  }

  int get totalDay {
    if (_cycle?.startDate == null || _cycle?.endDate == null) return 0;
    return _cycle!.endDate!.difference(_cycle!.startDate!).inDays + 1;
  }

  double get progressPercentage {
    if (totalDay == 0) return 0;
    return (currentDay / totalDay * 100).clamp(0, 100);
  }

  bool get isCycleEndingSoon {
    if (_cycle?.endDate == null) return false;
    final daysRemaining = _cycle!.endDate!.difference(DateTime.now()).inDays;
    return daysRemaining <= 7 && daysRemaining > 0;
  }

  int get daysRemaining {
    if (_cycle?.endDate == null) return 0;
    return _cycle!.endDate!.difference(DateTime.now()).inDays;
  }

  // ================ Helper =================
  void _setLoading(bool loading) {
    Logger.debug("[PondFeedCycleLogic] - _setLoading", "STATE CHANGE - isLoading: $_isLoading -> $loading");
    _isLoading = loading;
    notifyListeners();
    Logger.debug("[PondFeedCycleLogic] - _setLoading", "Listeners notified - isLoading: $loading");
  }

  void _setCycle(PondFeedCycleModel? newCycle) {
    Logger.debug("[PondFeedCycleLogic] - _setCycle", "STATE CHANGE - cycle: $_cycle -> $newCycle");
    _cycle = newCycle;
    notifyListeners();
    Logger.debug("[PondFeedCycleLogic] - _setCycle", "Listeners notified - cycle updated");
  }

  void _setInitialized(bool initialized) {
    Logger.debug("[PondFeedCycleLogic] - _setInitialized", "STATE CHANGE - isInitialized: $_isInitialized -> $initialized");
    _isInitialized = initialized;
    notifyListeners();
    Logger.debug("[PondFeedCycleLogic] - _setInitialized", "Listeners notified - isInitialized: $initialized");
  }

  void _showPopup(String status, String title, String message) {
    Logger.info("[PondFeedCycleLogic] - _showPopup", "Showing popup - Status: $status, Title: $title, Message: $message");
    onShowPopupInfo(status, title, message);
  }

  // ================= Business Logic =================
  Future<void> init() async {
    Logger.debug("[PondFeedCycleLogic] - init", "START - isInitialized: $_isInitialized");
    
    if (_isInitialized) {
      Logger.debug("[PondFeedCycleLogic] - init", "SKIP - Already initialized");
      return;
    }

    Logger.debug("[PondFeedCycleLogic] - init", "Proceeding with initialization");
    await fetchCycleData();
    _setInitialized(true);
    Logger.info("[PondFeedCycleLogic] - init", "SUCCESS - Logic initialized");
  }

  Future<void> fetchCycleData() async {
    Logger.debug("[PondFeedCycleLogic] - fetchCycleData", "START - isLoading: $_isLoading, cycle: $_cycle");
    _setLoading(true);

    try {
      Logger.debug("[PondFeedCycleLogic] - fetchCycleData", "Simulating API call with delay");
      await Future.delayed(const Duration(seconds: 1));
      
      final mockCycle = PondFeedCycleModel(
        startDate: DateTime(2025, 8, 1),
        endDate: DateTime(2025, 9, 15),
      );
      
      Logger.debug("[PondFeedCycleLogic] - fetchCycleData", "Mock data created: $mockCycle");
      _setCycle(mockCycle);
      
      _showPopup("success", "Berhasil", "Data siklus berhasil dimuat");
      Logger.info("[PondFeedCycleLogic] - fetchCycleData", "SUCCESS - Cycle data loaded: $mockCycle");
      
    } catch (e, stackTrace) {
      Logger.error("[PondFeedCycleLogic] - fetchCycleData", "EXCEPTION - Error: $e, StackTrace: $stackTrace");
      _showPopup("error", "Gagal", "Gagal memuat data siklus");
      
    } finally {
      _setLoading(false);
      Logger.debug("[PondFeedCycleLogic] - fetchCycleData", "END - isLoading: false");
    }
  }

  Future<void> startCycle() async {
    Logger.debug("[PondFeedCycleLogic] - startCycle", "START - isLoading: $_isLoading, current cycle: $_cycle");
    
    if (_cycle != null) {
      Logger.warning("[PondFeedCycleLogic] - startCycle", "Cycle already exists - current: $_cycle");
      _showPopup("warning", "Peringatan", "Siklus sudah berjalan");
      return;
    }

    _setLoading(true);

    try {
      Logger.debug("[PondFeedCycleLogic] - startCycle", "Simulating cycle start process");
      await Future.delayed(const Duration(seconds: 1));
      
      final now = DateTime.now();
      final newCycle = PondFeedCycleModel(
        startDate: now,
        endDate: now.add(const Duration(days: 45)),
      );
      
      Logger.debug("[PondFeedCycleLogic] - startCycle", "New cycle created: $newCycle");
      _setCycle(newCycle);
      
      _showPopup("success", "Berhasil", "Siklus budidaya berhasil dimulai");
      Logger.info("[PondFeedCycleLogic] - startCycle", "SUCCESS - Cycle started: $newCycle");
      
    } catch (e, stackTrace) {
      Logger.error("[PondFeedCycleLogic] - startCycle", "EXCEPTION - Error: $e, StackTrace: $stackTrace");
      _showPopup("error", "Gagal", "Gagal memulai siklus budidaya");
      
    } finally {
      _setLoading(false);
      Logger.debug("[PondFeedCycleLogic] - startCycle", "END - isLoading: false");
    }
  }

  Future<void> stopCycle() async {
    Logger.debug("[PondFeedCycleLogic] - stopCycle", "START - isLoading: $_isLoading, current cycle: $_cycle");
    
    if (_cycle == null) {
      Logger.warning("[PondFeedCycleLogic] - stopCycle", "No active cycle to stop");
      _showPopup("warning", "Peringatan", "Tidak ada siklus yang aktif");
      return;
    }

    _setLoading(true);

    try {
      Logger.debug("[PondFeedCycleLogic] - stopCycle", "Simulating cycle stop process");
      await Future.delayed(const Duration(seconds: 1));
      
      final stoppedCycle = _cycle;
      _setCycle(null);
      
      _showPopup("success", "Berhasil", "Siklus budidaya berhasil dihentikan");
      Logger.info("[PondFeedCycleLogic] - stopCycle", "SUCCESS - Cycle stopped: $stoppedCycle");
      
    } catch (e, stackTrace) {
      Logger.error("[PondFeedCycleLogic] - stopCycle", "EXCEPTION - Error: $e, StackTrace: $stackTrace");
      _showPopup("error", "Gagal", "Gagal menghentikan siklus budidaya");
      
    } finally {
      _setLoading(false);
      Logger.debug("[PondFeedCycleLogic] - stopCycle", "END - isLoading: false");
    }
  }

  Future<void> refresh() async {
    Logger.debug("[PondFeedCycleLogic] - refresh", "START - Manual refresh triggered");
    await fetchCycleData();
    Logger.debug("[PondFeedCycleLogic] - refresh", "END - Refresh completed");
  }

  // ================= Utility Methods =================
  void logCurrentState() {
    Logger.debug("[PondFeedCycleLogic] - logCurrentState", """
    CURRENT STATE:
    - isLoading: $_isLoading
    - isInitialized: $_isInitialized
    - cycle: $_cycle
    - isCycleStarted: $isCycleStarted
    - currentDay: $currentDay
    - totalDay: $totalDay
    - progressPercentage: $progressPercentage%
    - isCycleEndingSoon: $isCycleEndingSoon
    - daysRemaining: $daysRemaining
    """);
  }

  @override
  void dispose() {
    Logger.debug("[PondFeedCycleLogic] - dispose", "Disposing logic controller");
    super.dispose();
  }
}