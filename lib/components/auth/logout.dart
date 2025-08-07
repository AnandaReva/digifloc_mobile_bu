import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:flutter/material.dart';

class LogoutUI extends StatelessWidget {
  const LogoutUI({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.logout), // Gambar pintu terbuka
      tooltip: "Logout",
      color: Colors.redAccent,
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Logout"),
            content: const Text("Are you sure you want to logout?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Logout"),
              ),
            ],
          ),
        );

        if (confirm == true) {
          await LogoutLogic.execute();
        }
      },
    );
  }
}



class LogoutLogic {
  static Future<void> execute() async {
    Logger.warning("LogoutLogic", "⚠️ Triggering logout procedure...");

    // 1. Clear local storage
    Logger.info("LogoutLogic", "Clearing local storage...");
    await SharedPreference.clearLocalStorageAll();

    // 2. Clear global variables
    Logger.info("LogoutLogic", "Clearing global variables...");
    GlobalVar.clearGlobalVar();

    // 3. Redirect to login page
    Logger.info("LogoutLogic", "Redirecting to login...");
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/login");
    } else {
      Logger.error("LogoutLogic", "Router not initialized.");
    }
  }
}





/* @hunterkiller
call exp :
 await Logout.logoutHandler(router);. */
