import 'dart:async';
import 'dart:io';

import 'package:digifloc_mobile_service/components/notification/notificationListpage.dart';
import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/components/pond/pondListPage.dart';

import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:digifloc_mobile_service/components/auth/login.dart';
import 'package:digifloc_mobile_service/components/auth/verifyResetPassword.dart';
import 'package:digifloc_mobile_service/startup/startup.dart';
import 'package:digifloc_mobile_service/components/auth/resetPassword.dart';
import 'package:digifloc_mobile_service/components/onboarding/welcomeScreen.dart';

import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:app_links/app_links.dart';
import 'package:intl/date_symbol_data_http_request.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ============= FIREBASE ============= //
  try {
    await Firebase.initializeApp();
    Logger.info("main", "✅ Firebase initialized successfully.");
  } catch (e, stack) {
    Logger.critical("main", "❌ Failed to initialize Firebase: $e\n$stack");

    exit(1);
  }

  // ============= TIME ============= //
  await initializeDateFormatting('id_ID', "id_ID");

  // ============= SYSTEM UI ============= //

  // Configure system UI for normal app usage (dashboard, etc.)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // Enable status bar by default
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  // Load .env
  try {
    await dotenv.load(fileName: ".env");
    Logger.info("main", "✅ .env file loaded successfully.");
  } catch (e) {
    Logger.critical("main", "❌ Failed to load .env file: $e");
  }

  // ============= ENV CHECK ============= //
  bool isEnvOk = StartUp.envCheck();
  if (!isEnvOk) exit(1);

  // ============== SESSION CHECK =============== //
  bool isAuthenticated = await StartUp.sessionCheck();

  if (isAuthenticated) {
    // ============ LOCAL NOTIFICATION ========//
    bool isFcmTokenOk = await StartUp.checkFCMToken();
    if (!isFcmTokenOk) {
      Logger.error("StartUp", "❌ FCM token invalid. Forcing re-login...");

      isAuthenticated = false;
      await SharedPreference.clearLocalStorageAll();
    }
  } else {
    Logger.warning(
      "main",
      "⚠️ User not authenticated. Skipping FCM check until login.",
    );
  }

  // Router init
  final router = GoRouter(
    initialLocation: isAuthenticated ? '/pond-list-page' : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => LoginScreenUI()),

      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordScreenUI(),
      ),
      GoRoute(
        path: '/reset-password-verify',
        builder: (context, state) => VerifyResetPasswordUI(),
      ),

      GoRoute(
        path: '/pond-list-page',
        builder: (context, state) => PondListPageui(),
      ),

      GoRoute(
        path: '/pond-detail',
        builder: (context, state) =>
            PondDetailPage(pondId: GlobalVar.currPondId),
      ),

      GoRoute(
        path: '/notification',
        builder: (context, state) => NotificationListUI(),
      ),
    ],
  );

  GlobalVar.router = router;

  // Deep link handler
  final AppLinks appLinks = AppLinks();

  // Initial link
  final Uri? initialUri = await appLinks.getInitialLink();
  _handleIncomingUri(initialUri, router);

  // Listen to future links
  appLinks.uriLinkStream.listen((Uri? uri) {
    _handleIncomingUri(uri, router);
  });

  runApp(MyApp(router: router));
}

class MyApp extends StatelessWidget {
  final GoRouter router;

  const MyApp({required this.router, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(fontFamily: 'Poppins'),
    );
  }
}

// Deep link handler
void _handleIncomingUri(Uri? uri, GoRouter router) {
  if (uri == null) return;

  Logger.info("_handleIncomingUri", "📨 Received deep link: $uri");

  if (uri.scheme == 'digifloc' && uri.host == 'reset-password-verify') {
    final token = uri.queryParameters['token'];
    Logger.info("_handleIncomingUri", "📨 Token extracted: $token");

    if (token != null && token.isNotEmpty) {
      GlobalVar.resetToken = token;

      // Delay navigation until after first build frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        router.go('/reset-password-verify');
      });
    }
  }
}
