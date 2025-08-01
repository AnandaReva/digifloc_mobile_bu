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
  Size get preferredSize => const Size.fromHeight(80); // sedikit lebih tinggi
}

class _AppBarUIState extends State<AppBarUI> {
  final AppBarLogic logic = AppBarLogic();
  String fullName = '';
  String username = '';
  String email = '';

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
          username = userData['username'] ?? '';
          email = userData['email'] ?? '';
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
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            logic.appName,
            style: const TextStyle(
              fontSize: GlobalVar.fontSizeLarge,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'v${logic.appVersion}',
            style: TextStyle(
              fontSize: GlobalVar.fontSizeSmall,
              color: Colors.white70,
            ),
          ),
          if (fullName.isNotEmpty || username.isNotEmpty)
            Text(
              '👤 $fullName ($username)',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          if (email.isNotEmpty)
            Text(
              '📧 $email',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
        ],
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 12),
          child: LogoutUI(),
        ),
      ],
    );
  }
}

class AppBarLogic {
  final String _appName = AppInfo.getAppName;
  final String _appVersion = AppInfo.getAppVersion;

  String get appName => _appName;
  String get appVersion => _appVersion;
}
