// app_bar_ui.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/app_bar/logic/app_bar_logic.dart';
import 'package:digifloc_mobile_service/features/sso/login/logout/ui/logout_ui.dart';

class AppBarUI extends StatelessWidget implements PreferredSizeWidget {
  const AppBarUI({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppBarLogic>(
      create: (context) {
        final logic = AppBarLogic();
        Future.microtask(() => logic.init());
        return logic;
      },
      child: Consumer<AppBarLogic>(
        builder: (context, logic, _) {
          final model = logic.model;

          return AppBar(
            backgroundColor: AppTheme.primaryColor,
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ---------- USER INFO ----------
                Row(
                  children: [
                    const LogoutUi(),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          model.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          model.role,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'v${model.appVersion}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // ---------- NOTIFICATION ----------
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const CircleAvatar(
                        backgroundColor: AppTheme.secondaryColor,
                        child: Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                        ),
                      ),
                      tooltip: "Notification",
                      onPressed: () => logic.toNotificationList(),
                    ),
                    if (model.notificationCount > 0)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerColor,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            '${model.notificationCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
