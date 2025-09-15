// ====================== PROVIDER / LOGIC ======================
import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/features/common/app_bar/model/app_bar_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/repository/main/user_notification_repository.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';



class AppBarLogic extends ChangeNotifier {
  AppBarModel _model = AppBarModel(
    fullName: '',
    role: '',
    notificationCount: 0,
    appVersion: AppConstants.appVersion,
  );

  AppBarModel get model => _model;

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
        _model = AppBarModel.fromJson(
          userData,
          notificationCount: _model.notificationCount,
          appVersion: AppConstants.appVersion,
        );
      } catch (e) {
        Logger.error("init", "❌ Error parsing user_data: $e");
        _model = _model.copyWith(fullName: 'Unknown', role: 'Unknown');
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

  void toNotificationList() {
    final appRouter = AppRouter(isAuthenticated: true);
    appRouter.router.push("/notification");
  }

  // ---------------  GET NOTIFICATION COUNT -------------------//
  Future<void> _getNotificationCount() async {
    try {
      final api = ApiMainService();
      final repo = UserNotificationRepository(api);

      final response = await repo.getUserNotificationCount();
      Logger.debug("_getNotificationCount", "response: $response");

      if (response["success"] != true) {
        Logger.debug("_getNotificationCount", "Request failed: $response");
        return;
      }

      final errorCode = response['error_code'];
      final payload = response['payload'] ?? {};

      if (payload["status"] != "success") {
        Logger.debug("_getNotificationCount", "ErrorCode: $errorCode");
        return;
      }

      final count = payload['notification_total'] ?? 0;
      _model = _model.copyWith(notificationCount: count);

      Logger.debug("_getNotificationCount", "notificationCount: $count");
      safeNotifyListeners();
    } catch (e, stackTrace) {
      Logger.debug("_getNotificationCount", "Exception: $e\nStackTrace: $stackTrace");
    }
  }

  // ================== POOLING NOTIFICATION COUNT ================== //
  Timer poolingNotificationCount(Function() callback) {
    _notificationTimer?.cancel();
    _getNotificationCount();

    _notificationTimer = Timer.periodic(
      Duration(milliseconds: (AppConstants.notificationCountInterval * 1000).round()),
      (timer) async {
        await _getNotificationCount();
        callback();
      },
    );

    return _notificationTimer!;
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }
}
