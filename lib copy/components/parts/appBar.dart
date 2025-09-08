import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/components/auth/logout.dart';
import 'package:digifloc_mobile_service/config/config.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:digifloc_mobile_service/config/appInfo.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';

class AppBarUI extends StatelessWidget implements PreferredSizeWidget {
  const AppBarUI({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppBarLogic>(
      create: (context) {
        final logic = AppBarLogic();
        Future.microtask(() => logic.init());
        return logic;
      },
      child: Consumer<AppBarLogic>(
        builder: (context, logic, _) {
          return AppBar(
            backgroundColor: GlobalVar.primaryColor,
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ====================== KIRI: LOGOUT + INFO USER ======================
                Row(
                  children: [
                    const LogoutUI(),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          logic._fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          logic._role, // Role user di bawahnya
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'v${logic._appVersion}', // Versi APP ditengah
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // ====================== KANAN: NOTIFIKASI DENGAN BADGE ======================
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const CircleAvatar(
                        backgroundColor: GlobalVar.secondaryColor,
                        child: Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                        ),
                      ),
                      tooltip: "Notification",
                      onPressed: () {
                        logic._toNotificationList();
                      },
                    ),

                    // Badge notification count onlyshowed when > 0
                    if (logic._notificationCount > 0)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: GlobalVar
                                .dangerColor, // Warna badge sesuai referensi
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            '${logic._notificationCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ====================== PROVIDER / LOGIC ======================
class AppBarLogic extends ChangeNotifier {
  String _fullName = '';
  String _role = '';
  int _notificationCount = 0; // Default 0

  final String _appVersion = AppInfo.getAppVersion;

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
