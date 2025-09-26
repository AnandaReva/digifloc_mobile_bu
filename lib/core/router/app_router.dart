import 'dart:convert';

import 'package:digifloc_mobile_service/features/common/presentation/notification/ui/notification_list_ui.dart';
import 'package:digifloc_mobile_service/features/onboarding/onboarding_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_activity/ui/pond_activity_list_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_detail/ui/pond_detail_ui.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_list/ui/pond_list_ui.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/login/ui/login_ui.dart';

import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/ui/reset_password_ui.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/ui/reset_password_verify_ui.dart';
import 'package:digifloc_mobile_service/main.dart';

import 'package:go_router/go_router.dart';

class AppRouter {
  final bool isAuthenticated;

  AppRouter({required this.isAuthenticated});

  late final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: isAuthenticated ? '/pond-list' : '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const OnboardingUi()),
      GoRoute(path: '/login', builder: (context, state) => LoginUi()),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordUi(),
      ),
      GoRoute(
        path: '/reset-password-verify',
        name: 'reset-password-verify',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordVerifyUi(token: token);
        },
        redirect: (context, state) {
          // Ambil parameter dari deep link
          final fromDeepLink = state.extra as bool? ?? false;

          // Jika dari deep link, biarkan walau belum login
          if (fromDeepLink) return null;

          // Jika tidak dari deep link dan user belum login, arahkan ke onboarding
          if (!isAuthenticated) return '/';
          return null;
        },
      ),

      GoRoute(
        path: '/pond-list',
        builder: (context, state) {
          return PondListUi(); // ✅ ini benar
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
        path: '/pond-activity',

         builder: (context, state) {
          final currPondDataString = state.uri.queryParameters['currPondData'];

          final currPondData = currPondDataString != null
              ? Map<String, dynamic>.from(
                  jsonDecode(Uri.decodeComponent(currPondDataString)),
                )
              : <String, dynamic>{};

          return PondActivityListUi(currPondData: currPondData);
        },


      ),

      GoRoute(
        path: '/notification-list',
        builder: (context, state) => NotificationListUi(),
      ),
    ],
  );
}
