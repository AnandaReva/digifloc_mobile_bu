import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedLogic with ChangeNotifier {
  final className = "[PondFeedLogic]";

  // ================= State =================
  bool _isDisposed = false;
  bool _isInitialized = false;

  BuildContext? _currentContext;

  double? _currentFeedWeight;
  double? _feedCapacity;
  double? _dispenseWeight;
  bool _isLoading = false;

  // ================= Callbacks =================
  final Function() onNavigateToFeedDispense;

  PondFeedLogic(PopupInfoLogic read, {required this.onNavigateToFeedDispense});

  // ================= Getters =================
  bool get isDisposed => _isDisposed;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;

  double? get currentFeedWeight => _currentFeedWeight;
  double? get feedCapacity => _feedCapacity;
  double? get dispenseWeight => _dispenseWeight;

  // ================ Helper =================
  void setContext(BuildContext context) {
    _currentContext = context;
  }

  void safeNotifyListeners() {
    if (_isDisposed) return;
    try {
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "$className - safeNotifyListeners",
        "Error notifying listeners: $e\n$stackTrace",
      );
    }
  }

  // === POPUP INFO ===
  void showPopup({
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    if (_currentContext == null) return;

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
    required String confirmText,
    VoidCallback? onCancel,
  }) {
    if (_currentContext == null) return;

    _currentContext!.read<PopupConfirmLogic>().show(
      title: title,
      message: message,
      onConfirm: onConfirm,
      confirmText: confirmText,
      onCancel: onCancel,
    );
  }

  // === LOADING SPINNER ===
  void showLoading() => LoadingSpinnerLogic.show();
  void hideLoading() => LoadingSpinnerLogic.hide();

  void _setLoading(bool value) {
    _isLoading = value;
    safeNotifyListeners();
  }

  // ================= Business Logic =================
  Future<void> init(Map<String, dynamic> currPondData) async {
    if (_isInitialized) {
      Logger.info("$className - init", "Sudah diinisialisasi, skip");
      return;
    }

    _isInitialized = true;

    showLoading();
    try {
      _currentFeedWeight = (currPondData['current_feed_weight'] ?? 0)
          .toDouble();
      _feedCapacity = (currPondData['feed_capacity_weight'] ?? 0).toDouble();
      _dispenseWeight = (currPondData['dispense_weight'] ?? 0).toDouble();

      _isInitialized = true;
      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.error("$className - init", "Error initializing: $e\n$stackTrace");
      showPopup(
        status: "error",
        title: "Gagal",
        message: "Gagal mendapatkan data pakan",
        caller: "init",
      );
    } finally {
      hideLoading();
    }
  }

  Future<void> dispenseFeed() async {
    _setLoading(true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (_currentFeedWeight != null && _dispenseWeight != null) {
        _currentFeedWeight = _currentFeedWeight! - _dispenseWeight!;
        showPopup(
          status: "success",
          title: "Berhasil",
          message: "Pakan berhasil diberikan",
        );
        safeNotifyListeners();
      }
    } catch (e, stackTrace) {
      Logger.error("$className - dispenseFeed", "Error: $e\n$stackTrace");
      showPopup(
        status: "error",
        title: "Gagal",
        message: "Gagal memberikan pakan",
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshFeedData(Map<String, dynamic> currPondData) async {
    try {
      final newCurrentWeight = (currPondData['current_feed_weight'] ?? 0).toDouble();
      final newCapacity = (currPondData['feed_capacity_weight'] ?? 0).toDouble();
      final newDispense = (currPondData['dispense_weight'] ?? 0).toDouble();
      bool hasChanged = false;

      if (_currentFeedWeight != newCurrentWeight) {
        _currentFeedWeight = newCurrentWeight;
        hasChanged = true;
      }
      if (_feedCapacity != newCapacity) {
        _feedCapacity = newCapacity;
        hasChanged = true;
      }
      if (_dispenseWeight != newDispense) {
        _dispenseWeight = newDispense;
        hasChanged = true;
      }

      if (hasChanged) {
        Logger.info(className, "Data pakan diperbarui: $_currentFeedWeight kg");
        safeNotifyListeners();
      }
    } catch (e, stackTrace) {
      Logger.error("$className - refreshFeedData", "Error: $e\n$stackTrace");
    }
  }

  // ================= Lifecycle =================
  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
