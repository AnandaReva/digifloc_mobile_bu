import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';

class LogoutLogic {
  static Future<void> execute(BuildContext context) async {
    Logger.warning("LogoutLogic", "⚠️ Triggering logout procedure...");

    // 1. Clear local storage
    Logger.info("LogoutLogic", "Clearing local storage...");
    await SharedPreference.clearLocalStorageAll();

    // 2. Redirect to login page
    Logger.info("LogoutLogic", "Redirecting to login...");
    context.go("/login");
  }
}
