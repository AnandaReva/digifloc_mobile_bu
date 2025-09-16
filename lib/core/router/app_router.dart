import 'dart:convert';

import 'package:digifloc_mobile_service/features/common/notification/ui/notification_list_ui.dart';
import 'package:digifloc_mobile_service/features/onboarding/onboarding_ui.dart';
import 'package:digifloc_mobile_service/features/pond/pond_activity/ui/pond_activity_list_ui.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/ui/pond_detail_ui.dart';
import 'package:digifloc_mobile_service/features/sso/login/ui/login_ui.dart';

import 'package:digifloc_mobile_service/features/sso/reset-password/ui/reset_password_ui.dart';
import 'package:digifloc_mobile_service/features/sso/reset-password/ui/reset_password_verify_ui.dart';

import 'package:go_router/go_router.dart';

class AppRouter {
  final bool isAuthenticated;

  AppRouter({required this.isAuthenticated});

  late final GoRouter router = GoRouter(
    initialLocation: isAuthenticated ? '/pond-list-page' : '/welcome',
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
        path: '/pond-list-page',
        builder: (context, state) => PondActivityListUI(),
      ),
      // GoRoute(
      //   path: '/pond-detail/:pondId',
      //   builder: (context, state) {
      //     final pondId = int.parse(state.pathParameters['pondId']!);
      //     return PondDetailUi( pondId: pondId);
      //   },
      // ),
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
