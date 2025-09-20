import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/main.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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
