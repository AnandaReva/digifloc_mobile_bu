import 'dart:convert';
import 'package:digifloc_mobile_service/components/auth/logout.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/config/appInfo.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';

class AppBarUI extends StatefulWidget implements PreferredSizeWidget {
  const AppBarUI({Key? key}) : super(key: key);

  @override
  _AppBarUIState createState() => _AppBarUIState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AppBarUIState extends State<AppBarUI> {
  final AppBarLogic logic = AppBarLogic();
  String fullName = '';

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final userDataStr = await SharedPreference.getLocalStorage("user_data");
    if (userDataStr != null && userDataStr is String) {
      try {
        final userData = jsonDecode(userDataStr);
        setState(() {
          fullName = userData['full_name'] ?? '';
        });
      } catch (e) {
        debugPrint("❌ Error parsing user_data: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: GlobalVar.primaryColor,
      automaticallyImplyLeading: false,
      // leading: const LogoutUI(),
      title: Row(
        children: [
          const LogoutUI(),
          const SizedBox(width: 16), // Atur jarak ini
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Halo, $fullName",
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'v${logic.appVersion}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
class AppBarLogic {
  final String _appVersion = AppInfo.getAppVersion;

  String get appVersion => _appVersion;
}