import 'dart:convert';

import 'package:digifloc_mobile_service/features/common/presentation/notification/ui/notification_list_ui.dart';
import 'package:digifloc_mobile_service/features/onboarding/onboarding_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_activity/logic/pond_activity_list_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_activity/ui/pond_activity_list_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/logic/pond_detail_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/ui/pond_detail_ui.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/login/ui/login_ui.dart';

import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/ui/reset_password_ui.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/ui/reset_password_verify_ui.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AppRouter {
  final bool isAuthenticated;

  AppRouter({required this.isAuthenticated});

  late final GoRouter router = GoRouter(
    initialLocation: isAuthenticated ? '/pond-list-page' : '/on-boarding',
    routes: [
      GoRoute(
        path: '/on-boarding',
        builder: (context, state) => const OnboardingUi(),
      ),
      GoRoute(path: '/login', builder: (context, state) => LoginUi()),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordUi(),
      ),
      GoRoute(
        path: '/reset-password-verify',
        builder: (context, state) => ResetPasswordVerifyUi(),
      ),
      GoRoute(
        path: '/pond-list',
        builder: (context, state) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => PondActivityListLogic()),
              ChangeNotifierProvider(create: (_) => PondDetailLogic()),
            ],
            child: PondActivityListUI(),
          );
        },
      ),

      GoRoute(
        path: '/pond-detail',
        builder: (context, state) {
          final currPondDataString = state.uri.queryParameters['currPondData'];

          final currPondData = currPondDataString != null
              ? Map<String, dynamic>.from(
                  jsonDecode(Uri.decodeComponent(currPondDataString)),
                )
              : <String, dynamic>{};

          return PondDetailUi(currPondData: currPondData);
        },
      ),

      GoRoute(
        path: '/notification',
        builder: (context, state) => NotificationListUi(),
      ),
    ],
  );
}
