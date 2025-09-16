// ====================== PROVIDER / LOGIC ======================
import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/features/common/model/app_bar_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:digifloc_mobile_service/core/repository/main/notification_repository.dart';
import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:go_router/go_router.dart';

class AppBarLogic extends ChangeNotifier {
  AppBarModel _model = AppBarModel(
    fullName: '',
    role: '',
    unreadNotificationCount: 0,
    appVersion: AppConstants.appVersion,
  );

  AppBarModel get model => _model;

  bool _isInitialized = false;
  Timer? _notificationTimer;

  void safeNotifyListeners() {
    try {
      Logger.debug(
        "[AppBarLogic] - safeNotifyListeners",
        "📍 notifyListeners dipanggil",
      );
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "[AppBarLogic] - safeNotifyListeners",
        "❌ Error notifyListeners: $e\n$stackTrace",
      );
    }
  }

  Future<void> init() async {
    Logger.debug("[AppBarLogic] - init", "📍 Init dipanggil");
    if (_isInitialized) {
      Logger.debug("[AppBarLogic] - init", "⏭ Sudah initialized, return");
      return;
    }
    _isInitialized = true;

    final userDataStr = await SharedPreference.getLocalStorage("user_data");
    Logger.debug("[AppBarLogic] - init", "user_data (raw): $userDataStr");

    if (userDataStr != null && userDataStr is String) {
      try {
        final userData = jsonDecode(userDataStr);
        Logger.debug("[AppBarLogic] - init", "✅ user_data ter-parse: $userData");

        _model = AppBarModel.fromJson(
          userData,
          unreadNotificationCount: _model.unreadNotificationCount,
          appVersion: AppConstants.appVersion,
        );
        Logger.debug(
          "[AppBarLogic] - init",
          "📌 Model diperbarui: fullName=${_model.fullName}, role=${_model.role}, notifCount=${_model.unreadNotificationCount}",
        );
      } catch (e) {
        Logger.error("[AppBarLogic] - init", "❌ Error parsing user_data: $e");
        _model = _model.copyWith(fullName: 'Unknown', role: 'Unknown');
      }
    }

    poolingNotificationCount(() {
      Logger.debug(
        "[AppBarLogic] - poolingNotificationCount",
        '⏳ Loop executed at: ${DateTime.now()}',
      );
    });

    safeNotifyListeners();
  }

   void toNotificationList(BuildContext context) {
    Logger.debug("[AppBarLogic] - toNotificationList", "START");
    context.push('/notification-list');
    Logger.info("[AppBarLogic] - toNotificationList", "Navigating to pond-list screen");
    Logger.debug("[AppBarLogic] - toNotificationList", "END");
  }

  // ---------------  GET NOTIFICATION COUNT -------------------//
Future<void> _getNotificationCount() async {
  Logger.debug("[AppBarLogic] - _getNotificationCount", "📍 Dipanggil");
  try {
    final api = ApiMainService();
    final repo = NotificationRepository(api);

    final response = await repo.getUserNotificationCount();
    Logger.debug("[AppBarLogic] - _getNotificationCount", "🔗 response: $response");


    final errorCode = response['error_code'];
    final rawPayload = response['payload'];
    final payload = rawPayload is Map
        ? Map<String, dynamic>.from(rawPayload)
        : {};

    if (payload["status"] != "success") {
      Logger.debug("[AppBarLogic] - _getNotificationCount", "❌ Request gagal: $response");
      return;
    }

    Logger.debug("[AppBarLogic] - _getNotificationCount", "📦 payload: $payload");

    if (payload["status"]?.toString() != "success") {
      Logger.debug("[AppBarLogic] - _getNotificationCount", "⚠️ ErrorCode: $errorCode");
      return;
    }

    final count = int.tryParse(payload['notification_total']?.toString() ?? "0") ?? 0;
    _model = _model.copyWith(unreadNotificationCount: count);

    Logger.debug("[AppBarLogic] - _getNotificationCount", "🔔 unreadNotificationCount diperbarui: $count");
    safeNotifyListeners();
  } catch (e, stackTrace) {
    Logger.error(
      "[AppBarLogic] - _getNotificationCount",
      "❌ Exception: $e\nStackTrace: $stackTrace",
    );
  }
}

  // ================== POOLING NOTIFICATION COUNT ================== //
  Timer poolingNotificationCount(Function() callback) {
    Logger.debug("[AppBarLogic] - poolingNotificationCount", "📍 Setup pooling interval");
    _notificationTimer?.cancel();
    _getNotificationCount();

    _notificationTimer = Timer.periodic(
      Duration(milliseconds: (AppConstants.notificationCountInterval * 1000).round()),
      (timer) async {
        Logger.debug("[AppBarLogic] - poolingNotificationCount", "🔄 Interval tick");
        await _getNotificationCount();
        callback();
      },
    );

    return _notificationTimer!;
  }

  @override
  void dispose() {
    Logger.debug("[AppBarLogic] - dispose", "🧹 Cancel timer & dispose");
    _notificationTimer?.cancel();
    super.dispose();
  }
}
