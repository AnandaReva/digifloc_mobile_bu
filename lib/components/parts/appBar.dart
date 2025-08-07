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
      backgroundColor: Colors.blue,
      automaticallyImplyLeading: false,
      title: SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center version
            Text(
              'v${logic.appVersion}',
              style: const TextStyle(
                fontSize: 15,
                color: Colors.white70,
              ),
            ),
            // Left name
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                fullName,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: const [
        LogoutUI(),
        SizedBox(width: 12),
      ],
    );
  }
}
class AppBarLogic {
  final String _appVersion = AppInfo.getAppVersion;

  String get appVersion => _appVersion;
}