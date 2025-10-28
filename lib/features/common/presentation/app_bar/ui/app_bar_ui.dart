import 'package:digifloc_mobile_service/features/sso/presentation/logout/logic/logout_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/app_bar/logic/app_bar_logic.dart';

class AppBarUi extends StatelessWidget implements PreferredSizeWidget {
  const AppBarUi({super.key});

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
      child: const _AppBarUiContent(),
    );
  }
}

class _AppBarUiContent extends StatelessWidget {
  const _AppBarUiContent();

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<AppBarLogic>();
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
              // Ganti bagian IconButton person
              PopupMenuButton<String>(

              
                tooltip: "Menu",
                icon: const CircleAvatar(
                  backgroundColor: AppTheme.secondaryColor,
                  child: Icon(Icons.person_2_outlined, color: Colors.white),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'settings':
                     // context.push('/settings');
                      break;
                    case 'logout':
                      final logic = LogoutLogic();
                      logic.showConfirmLogout(context);
                      break;
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  // PopupMenuItem<String>(
                  //   value: 'settings',
                  //   child: Row(
                  //     children: [
                  //       const Icon(Icons.settings, color: Colors.black54),
                  //       const SizedBox(width: 10),
                  //       const Text('Pengaturan'),
                  //     ],
                  //   ),
                  // ),
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        const Icon(Icons.logout, color: Colors.black54),
                        const SizedBox(width: 10),
                        const Text('Keluar'),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 5),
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
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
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
                onPressed: () => logic.toNotificationList(context),
              ),
              if (model.unreadNotificationCount > 0)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppTheme.dangerColor,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${model.unreadNotificationCount}',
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

          //  IconButton(onPressed: (){}, icon: const Icon(Icons.more_vert,color: Colors.white,),)
        ],
      ),
    );
  }
}

class SettingsUi extends StatelessWidget {
  const SettingsUi({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const CircleAvatar(
        backgroundColor: AppTheme.secondaryColor,
        child: Icon(Icons.settings, color: Colors.white),
      ),
      tooltip: "Pengaturan",
      onPressed: () {
      //  context.push('/settings'); // arahkan ke route settings
      },
    );
  }
}
