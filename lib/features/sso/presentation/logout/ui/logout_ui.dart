import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/logout/logic/logout_logic.dart';
import 'package:flutter/material.dart';

class LogoutUi extends StatelessWidget {
  const LogoutUi({super.key});

  @override
  Widget build(BuildContext context) {
    return const LogoutUiContent();
  }
}

class LogoutUiContent extends StatelessWidget {
  const LogoutUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const CircleAvatar(
        backgroundColor: AppTheme.secondaryColor,
        child: Icon(Icons.logout, color: Colors.white),
      ),
      tooltip: "Logout",
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Keluar"),
            content: const Text("Apakah Anda yakin ingin keluar?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "Batal",
                  style: TextStyle(color: AppTheme.primaryColor),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Keluar",
                  style: TextStyle(color: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
        );

        if (confirm == true) {
          await LogoutLogic.logout(context);
        }
      },
    );
  }
}
