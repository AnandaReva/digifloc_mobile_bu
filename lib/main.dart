import 'dart:async';
import 'dart:io';

import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/startup/startup.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/logic/reset_password_logic.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:app_links/app_links.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  Logger.info("main", "🚀 Starting application initialization");
  
  WidgetsFlutterBinding.ensureInitialized();
  Logger.info("main", "✅ WidgetsFlutterBinding.ensureInitialized() completed");

  // ============= FIREBASE ============= //
  try {
    Logger.info("main", "🔥 Initializing Firebase...");
    await Firebase.initializeApp();
    Logger.info("main", "✅ Firebase initialized successfully.");
  } catch (e, stack) {
    Logger.critical("main", "❌ Failed to initialize Firebase: $e\n$stack");
    exit(1);
  }

  // ============= SYSTEM UI ============= //
  Logger.info("main", "🎨 Configuring system UI...");
  
  // Configure system UI for normal app usage (dashboard, etc.)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  Logger.info("main", "✅ System UI overlay style configured");

  // Enable status bar by default
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );
  Logger.info("main", "✅ System UI mode configured");

  // Load .env
  try {
    Logger.info("main", "📁 Loading .env file...");
    await dotenv.load(fileName: ".env");
    Logger.info("main", "✅ .env file loaded successfully.");
  } catch (e) {
    Logger.critical("main", "❌ Failed to load .env file: $e");
  }

  // ============= ENV CHECK ============= //
  Logger.info("main", "🔍 Performing environment check...");
  bool isEnvOk = Startup.envCheck();
  Logger.debug("main", "Environment check result: $isEnvOk");
  
  if (!isEnvOk) {
    Logger.error("main", "❌ Environment check failed. Exiting application.");
    exit(1);
  }
  
  Logger.info("main", "✅ Environment check passed");

  // ============== SESSION CHECK =============== //
  Logger.info("main", "🔐 Checking user session...");
  bool isAuthenticated = await Startup.sessionCheck();
  Logger.debug("main", "Session check result: isAuthenticated = $isAuthenticated");

  if (isAuthenticated) {
    Logger.info("main", "👤 User is authenticated");
    
    // ============ LOCAL NOTIFICATION ========//
    Logger.info("main", "📱 Checking FCM token...");
    bool isFcmTokenOk = await Startup.checkFCMToken();
    Logger.debug("main", "FCM token check result: $isFcmTokenOk");
    
    if (!isFcmTokenOk) {
      Logger.error("main", "❌ FCM token invalid. Forcing re-login...");

      isAuthenticated = false;
      Logger.debug("main", "Mutating isAuthenticated: true → false");
      
      await SharedPreference.clearLocalStorageAll();
      Logger.info("main", "🧹 Cleared all local storage due to invalid FCM token");
    }

    Logger.debug("main", "🕐 Getting user timezone for authenticated user");
    // ============ TIMEZONE INIT ============//
    Startup.getTimezone();
    Logger.info("main", "✅ Timezone initialized for authenticated user");
  } else {
    Logger.warning(
      "main",
      "⚠️ User not authenticated. Skipping FCM check until login.",
    );
  }

  Logger.info("main", "🛣️ Initializing app router with isAuthenticated: $isAuthenticated");
  final appRouter = AppRouter(isAuthenticated: isAuthenticated);
  Logger.info("main", "✅ App router initialized");

  // ===== Buat instance ResetPasswordLogic =====
  Logger.info("main", "🔧 Creating ResetPasswordLogic instance...");
  final resetPasswordLogic = ResetPasswordLogic(
    popupInfoLogic: PopupInfoLogic(),
    onNavigateToLogin: () {
      Logger.debug("ResetPasswordLogic", "🔄 Navigating to login page via callback");
      appRouter.router.go('/login');
    },
  );
  Logger.info("main", "✅ ResetPasswordLogic instance created");

  // Deep link handler
  Logger.info("main", "🔗 Initializing deep link handling...");
  final AppLinks appLinks = AppLinks();
  Logger.info("main", "✅ AppLinks instance created");
  
  Logger.info("main", "🔍 Getting initial deep link...");
  final Uri? initialUri = await appLinks.getInitialLink();
  Logger.debug("main", "Initial deep link URI: $initialUri");
  
  Logger.info("main", "🔄 Handling initial URI with ResetPasswordLogic");
  ResetPasswordLogic.HandleIncomingUri(
    initialUri,
    appRouter.router,
    resetPasswordLogic,
  );

  Logger.info("main", "👂 Setting up deep link stream listener...");
  appLinks.uriLinkStream.listen((Uri? uri) {
    Logger.debug("main", "📨 Received deep link URI: $uri");
    Logger.info("main", "🔄 Handling incoming URI with ResetPasswordLogic");
    ResetPasswordLogic.HandleIncomingUri(
      uri,
      appRouter.router,
      resetPasswordLogic,
    );
  });
  Logger.info("main", "✅ Deep link listener configured");

  Logger.info("main", "🎬 Starting application with MultiProvider...");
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
  Logger.info("main", "✅ Application started successfully");
}

// main.dart
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  final GoRouter router;

  const MyApp({required this.router, super.key});

  @override
  Widget build(BuildContext context) {
    Logger.info("MyApp", "🏗️ Building MyApp widget");
    Logger.debug("MyApp", "Router instance: $router");

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(fontFamily: 'Poppins'),
    );
  }
}
