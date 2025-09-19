import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/main.dart';
import 'package:go_router/go_router.dart';

class LogoutLogic {
  static Future<void> logout() async {
    Logger.warning("[LogoutLogic] - logout", "⚠️ Triggering logout procedure...");

    // 1. Clear local storage
    Logger.info("[LogoutLogic] - logout", "Clearing local storage...");
    await SharedPreference.clearLocalStorageAll();

    // 2. Redirect ke login
    final ctx = navigatorKey.currentContext;
    if (ctx != null) {
      Logger.info("[LogoutLogic] - logout", "Redirecting to login...");
      ctx.go("/login");
    } else {
      Logger.error("[LogoutLogic] - logout", "❌ navigatorKey.currentContext NULL");
    }
  }
}
