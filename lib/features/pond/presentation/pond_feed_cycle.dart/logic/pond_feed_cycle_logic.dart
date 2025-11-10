import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_feed_cycle_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PondFeedCycleLogic with ChangeNotifier {
  final className = "[PondFeedCycleLogic]";

  // ================= State =================
  PondFeedCycleModel? _cycle;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isDisposed = false;

  BuildContext? _currentContext;

  // ================= Getters =================
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  PondFeedCycleModel? get cycle => _cycle;

  bool get isCycleStarted => _cycle?.startDate != null;

  String get startDateFormatted {
    if (_cycle?.startDate == null) return '-';
    final d = _cycle!.startDate!;
    return "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";
  }

  String get endDateFormatted {
    if (_cycle?.endDate == null) return '-';
    final d = _cycle!.endDate!;
    return "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";
  }

  String get currentDateFormatted {
    final d = DateTime.now();
    return "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";
  }

  int get runningDay {
    if (_cycle?.startDate == null) return 0;

    final now = DateTime.now();
    final startDate = _cycle!.startDate!;

    final today = DateTime(now.year, now.month, now.day);
    final cycleStartDate = DateTime(startDate.year, startDate.month, startDate.day);

    return today.difference(cycleStartDate).inDays + 1;
  }

  int get totalCycleDay {
    if (_cycle?.startDate == null || _cycle?.endDate == null) return 0;
    return _cycle!.endDate!.difference(_cycle!.startDate!).inDays + 1;
  }

  double get progressPercentage {
    if (totalCycleDay == 0) return 0;
    return (runningDay / totalCycleDay * 100).clamp(0, 100);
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
  void safeNotifyListeners() {
    if (_isDisposed) {
      Logger.warning("$className - safeNotifyListeners", "Already disposed, skip notify");
      return;
    }
    try {
      notifyListeners();
      Logger.debug("$className - safeNotifyListeners", "Listeners updated");
    } catch (e, s) {
      Logger.error("$className - safeNotifyListeners", "Error notify: $e\n$s");
    }
  }

  void _setLoading(bool loading) {
    Logger.debug("$className - _setLoading", "STATE CHANGE - isLoading=$_isLoading -> $loading");
    _isLoading = loading;
    safeNotifyListeners();
  }

  void _setCycle(PondFeedCycleModel? newCycle) {
    Logger.debug("$className - _setCycle", "STATE CHANGE - cycle=$_cycle -> $newCycle");
    _cycle = newCycle;
    safeNotifyListeners();
  }

  void _setInitialized(bool initialized) {
    Logger.debug("$className - _setInitialized", "STATE CHANGE - isInitialized=$_isInitialized -> $initialized");
    _isInitialized = initialized;
    safeNotifyListeners();
  }

  // === POPUP INFO ===
  void showPopup({
    required String status,
    required String title,
    required String message,
  }) {
    if (_currentContext == null) {
      Logger.warning("$className - showPopup", "Context null, cannot show popup");
      return;
    }
    _currentContext!.read<PopupInfoLogic>().show(
          status: status,
          title: title,
          message: message,
        );
  }

  // === POPUP CONFIRM ===
  void showConfirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String confirmText = "Ya",
    VoidCallback? onCancel,
  }) {
    if (_currentContext == null) {
      Logger.warning("$className - showConfirm", "Context null, cannot show confirm dialog");
      return;
    }
    _currentContext!.read<PopupConfirmLogic>().show(
          title: title,
          message: message,
          onConfirm: onConfirm,
          confirmText: confirmText,
          onCancel: onCancel,
        );
  }

  // === LOADING ===
  void showLoading() => LoadingSpinnerLogic.show();
  void hideLoading() => LoadingSpinnerLogic.hide();

  // ================= Business Logic =================
  Future<void> init(BuildContext context, int pondId) async {
    if (_isInitialized) {
      Logger.info("$className - init", "Already initialized, skip");
      return;
    }

    _currentContext = context;
    _setInitialized(true);

    Logger.debug("$className - init", "START - pondId: $pondId");
    await fetchCycleData(pondId);
    Logger.debug("$className - init", "END");
  }

  Future<void> fetchCycleData(int pondId) async {
    Logger.debug("$className - fetchCycleData", "START - pondId: $pondId, isLoading=$_isLoading");
    _setLoading(true);
    showLoading();

    try {
      final prefs = await SharedPreferences.getInstance();
      final startDateString = prefs.getString('cycle_start_date_$pondId');
      final endDateString = prefs.getString('cycle_end_date_$pondId');

      if (startDateString != null && endDateString != null) {
        final startDate = DateTime.parse(startDateString);
        final endDate = DateTime.parse(endDateString);
        _setCycle(PondFeedCycleModel(startDate: startDate, endDate: endDate));
        Logger.info("$className - fetchCycleData", "Loaded cycle data from SharedPreferences for pondId: $pondId");
      } else {
        Logger.info("$className - fetchCycleData", "No cycle data found in SharedPreferences for pondId: $pondId");
        _setCycle(null);
      }
    } catch (e, s) {
      Logger.error("$className - fetchCycleData", "EXCEPTION: $e\n$s");
      showPopup(status: "error", title: "Gagal", message: "Tidak bisa memuat data siklus");
    } finally {
      _setLoading(false);
      hideLoading();
      Logger.debug("$className - fetchCycleData", "END");
    }
  }

  Future<void> startCycle(int pondId) async {
    if (_cycle != null) {
      showPopup(status: "warning", title: "Peringatan", message: "Siklus sudah berjalan");
      return;
    }

    _setLoading(true);
    showLoading();
    try {
      final now = DateTime.now();
      final newCycle = PondFeedCycleModel(
        startDate: now,
        endDate: now.add(const Duration(days: 45)),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cycle_start_date_$pondId', newCycle.startDate!.toIso8601String());
      await prefs.setString('cycle_end_date_$pondId', newCycle.endDate!.toIso8601String());

      _setCycle(newCycle);
      showPopup(status: "success", title: "Berhasil", message: "Siklus budidaya berhasil dimulai");
      Logger.info("$className - startCycle", "Saved cycle data to SharedPreferences for pondId: $pondId");
    } catch (e, s) {
      Logger.error("$className - startCycle", "EXCEPTION: $e\n$s");
      showPopup(status: "error", title: "Gagal", message: "Tidak bisa memulai siklus");
    } finally {
      _setLoading(false);
      hideLoading();
    }
  }

  Future<void> stopCycle(int pondId) async {
    if (_cycle == null) {
      showPopup(status: "warning", title: "Peringatan", message: "Tidak ada siklus aktif");
      return;
    }

    showConfirm(
      title: "Hentikan Siklus",
      message: "Apakah Anda yakin ingin menghentikan siklus budidaya ini?",
      onConfirm: () async {
        _setLoading(true);
        showLoading();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('cycle_start_date_$pondId');
          await prefs.remove('cycle_end_date_$pondId');

          _setCycle(null);

          showPopup(status: "success", title: "Berhasil", message: "Siklus budidaya berhasil dihentikan");
          Logger.info("$className - stopCycle", "Removed cycle data from SharedPreferences for pondId: $pondId");
        } catch (e, s) {
          Logger.error("$className - stopCycle", "EXCEPTION: $e\n$s");
          showPopup(status: "error", title: "Gagal", message: "Tidak bisa menghentikan siklus");
        } finally {
          _setLoading(false);
          hideLoading();
        }
      },
    );
  }

  Future<void> refresh(int pondId) async {
    Logger.debug("$className - refresh", "Manual refresh triggered for pondId=$pondId");
    await fetchCycleData(pondId);
  }

  // ================= Utility =================
  void logCurrentState() {
    Logger.debug("$className - logCurrentState", """
    isLoading: $_isLoading
    isInitialized: $_isInitialized
    cycle: $_cycle
    isCycleStarted: $isCycleStarted
    runningDay: $runningDay
    totalCycleDay: $totalCycleDay
    progressPercentage: $progressPercentage
    isCycleEndingSoon: $isCycleEndingSoon
    daysRemaining: $daysRemaining
    """);
  }

  @override
  void dispose() {
    _isDisposed = true;
    Logger.debug("$className - dispose", "Logic disposed");
    super.dispose();
  }
}
