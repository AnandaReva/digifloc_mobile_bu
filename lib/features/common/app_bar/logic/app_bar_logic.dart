
// ====================== PROVIDER / LOGIC ======================
import 'dart:async';

import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:flutter/material.dart';

class AppBarLogic extends ChangeNotifier {
  String _fullName = '';
  String _role = '';
  int _notificationCount = 0; // Default 0

  final String _appVersion = AppConstants.appVersion;

  bool _isInitialized = false;
  Timer? _notificationTimer;

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "safeNotifyListeners",
        "Error calling notifyListeners: $e\n$stackTrace",
      );
    }
  }

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    final userDataStr = await SharedPreference.getLocalStorage("user_data");
    if (userDataStr != null && userDataStr is String) {
      try {
        final userData = jsonDecode(userDataStr);
        _fullName = userData['full_name'] ?? '';
        _role = userData['role'] ?? '';
      } catch (e) {
        Logger.error("init", "❌ Error parsing user_data: $e");
        _fullName = 'Unknown';
        _role = 'Unknown';
      }
    }

    poolingNotificationCount(() {
      Logger.debug(
        "poolingNotificationCount",
        'Async loop executed at: ${DateTime.now()}',
      );
    });

    notifyListeners();
  }

  void _toNotificationList() {
    final router = GlobalVar.router;
    if (router != null) {
      router.push("/notification");
    } else {
      Logger.debug("_toNotificationList", "Router not initialized");
    }
  }

  // ---------------  GET NOTIFICATION COUNT -------------------//
  Future<void> _getNotificationCount() async {
    try {
      final params = <String, dynamic>{};
      final response = await RequestHelper.mainProcess(
        processName: "get_user_notification_count",
        params: params,
      );

      Logger.debug("_getNotificationCount", "params: $params");
      Logger.debug("_getNotificationCount", "response: $response");

      final errorCode = response['error_code'];
      final payload = response['payload'];

      // Jika gagal, tampilkan log error
      if (payload["status"] != "success") {
        Logger.debug("_getNotificationCount", "ErrorCode: $errorCode");
        return;
      }

      // Ambil notification_total dengan aman
      _notificationCount = payload['notification_total'] ?? 0;

      Logger.debug(
        "_getNotificationCount",
        "notificationCount: $_notificationCount",
      );

      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.debug(
        "_getNotificationCount",
        "Exception: $e\nStackTrace: $stackTrace",
      );
    }
  }

  // ================== POOLING NOTIFICATION COUNT ================== //
  Timer poolingNotificationCount(Function() callback) {
    // Hentikan timer lama jika ada
    _notificationTimer?.cancel();

    // Jalankan langsung sekali
    _getNotificationCount();

    // Timer looping interval
    _notificationTimer = Timer.periodic(
      Duration(
        milliseconds: (Config.getNotificationCountInterval * 1000).round(),
      ),
      (timer) async {
        await _getNotificationCount();
        callback();
      },
    );

    return _notificationTimer!;
  }

  // Pastikan timer dihentikan saat provider dispose
  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }
}
