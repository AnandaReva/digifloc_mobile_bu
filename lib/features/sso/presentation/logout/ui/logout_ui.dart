import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/logout/logic/logout_logic.dart';
import 'package:flutter/material.dart';

class LogoutUi extends StatelessWidget {
  const LogoutUi({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = LogoutLogic();

    return IconButton(
      icon: const CircleAvatar(
        backgroundColor: AppTheme.secondaryColor,
        child: Icon(Icons.logout, color: Colors.white),
      ),
      tooltip: "Logout",
      onPressed: () {
        logic.showConfirmLogout(context);
      },
    );
  }
}
