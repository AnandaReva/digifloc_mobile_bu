import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/main.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:firebase_messaging/firebase_messaging.dart';

class LogoutLogic {
  final className = "[LogoutLogic]";

  /// 🔹 Tampilkan popup konfirmasi logout
  void showConfirmLogout(BuildContext context) {
    Logger.info("$className - showConfirmLogout", "Memanggil PopupConfirm");

    context.read<PopupConfirmLogic>().show(
      title: "Keluar",
      message: "Apakah Anda yakin ingin keluar?",
      confirmText: "Keluar",
      onConfirm: () async {
        await logout();
      },
      onCancel: () {
        Logger.info(
          "$className - showConfirmLogout",
          "User membatalkan logout",
        );
      },
    );
  }

  /// 🔹 Proses logout
  static Future<void> logout() async {
    final className = "[LogoutLogic]";

    Logger.warning("[$className - logout", "⚠️ Triggering logout procedure...");

    // 0. Delete FCM Token
    try {
      Logger.info("[$className - logout", "Deleting FCM token...");
      await FirebaseMessaging.instance.deleteToken();
      Logger.info("[$className - logout", "FCM token deleted successfully.");
    } catch (e) {
      Logger.error("[$className - logout", "Failed to delete FCM token: $e");
    }

    // 1. Clear local storage
    Logger.info("[$className - logout", "Clearing local storage...");
    await SharedPreference.clearLocalStorageAll();

    // 2. Redirect ke login
    final ctx = navigatorKey.currentContext;
    if (ctx != null) {
      Logger.info("[$className - logout", "Redirecting to login...");
      ctx.go("/login");
    } else {
      Logger.error(
        "[$className - logout",
        "❌ navigatorKey.currentContext NULL",
      );
    }
  }
}
