import 'dart:async';
import 'dart:io';

import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/startup/startup.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/logic/reset_password_logic.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:app_links/app_links.dart';
import 'package:provider/provider.dart';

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
  bool isEnvOk = Startup.envCheck();
  if (!isEnvOk) exit(1);

  // ============== SESSION CHECK =============== //
  bool isAuthenticated = await Startup.sessionCheck();

  if (isAuthenticated) {
    // ============ LOCAL NOTIFICATION ========//
    bool isFcmTokenOk = await Startup.checkFCMToken();
    if (!isFcmTokenOk) {
      Logger.error("main", "❌ FCM token invalid. Forcing re-login...");

      isAuthenticated = false;
      await SharedPreference.clearLocalStorageAll();
    }

    Logger.debug("main", "user authenticated , getting user timezone");
    // ============ TIMEZONE INIT ============//

    Startup.getTimezone();
  } else {
    Logger.warning(
      "main",
      "⚠️ User not authenticated. Skipping FCM check until login.",
    );
  }

  final appRouter = AppRouter(isAuthenticated: isAuthenticated);

  // ===== Buat instance ResetPasswordLogic =====
  final resetPasswordLogic = ResetPasswordLogic();

  // Deep link handler
  final AppLinks appLinks = AppLinks();
  final Uri? initialUri = await appLinks.getInitialLink();
  ResetPasswordLogic.HandleIncomingUri(
    initialUri,
    appRouter.router,
    resetPasswordLogic,
  );

  appLinks.uriLinkStream.listen((Uri? uri) {
    ResetPasswordLogic.HandleIncomingUri(
      uri,
      appRouter.router,
      resetPasswordLogic,
    );
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ResetPasswordLogic>.value(
          value: resetPasswordLogic,
        ),
      ],
      child: MyApp(router: appRouter.router),
    ),
  );
}

// main.dart
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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
/* void _handleIncomingUri(Uri? uri, GoRouter router, ResetPasswordLogic logic) {
  if (uri == null) return;

  Logger.info("_handleIncomingUri", "📨 Received deep link: $uri");

  if (uri.scheme == 'digifloc' && uri.host == 'reset-password-verify') {
    final token = uri.queryParameters['token'];
    Logger.info("_handleIncomingUri", "📨 Token extracted: $token");

    if (token != null && token.isNotEmpty) {
      // Simpan token di model melalui logic
      logic.setResetToken(token);

      // Navigasi setelah first frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        router.go('/reset-password-verify');
      });
    }
  }
}
 */
