import 'dart:async';
import 'dart:io';

import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/startup/startup.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/ui/popup_confirm_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/ui/popup_info_ui.dart';
import 'package:digifloc_mobile_service/features/sso/presentation/reset-password/logic/reset_password_logic.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:app_links/app_links.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  final functionName = "main";
  Logger.info(functionName, "🚀 Starting application initialization");

  WidgetsFlutterBinding.ensureInitialized();
  Logger.info(
    functionName,
    "✅ WidgetsFlutterBinding.ensureInitialized() completed",
  );

  // ============= FIREBASE ============= //
  try {
    Logger.info(functionName, "🔥 Initializing Firebase...");
    await Firebase.initializeApp();
    Logger.info(functionName, "✅ Firebase initialized successfully.");
  } catch (e, stack) {
    Logger.critical(
      functionName,
      "❌ Failed to initialize Firebase: $e\n$stack",
    );
    exit(1);
  }

  // ============= SYSTEM UI ============= //
  Logger.info(functionName, "🎨 Configuring system UI...");

  // Configure system UI for normal app usage (dashboard, etc.)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  Logger.info(functionName, "✅ System UI overlay style configured");

  // Enable status bar by default
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );
  Logger.info(functionName, "✅ System UI mode configured");

  // Load .env
  try {
    Logger.info(functionName, "📁 Loading .env file...");
    await dotenv.load(fileName: ".env");
    Logger.info(functionName, "✅ .env file loaded successfully.");
  } catch (e) {
    Logger.critical(functionName, "❌ Failed to load .env file: $e");
  }

  // ============= ENV CHECK ============= //
  Logger.info(functionName, "🔍 Performing environment check...");
  bool isEnvOk = Startup.envCheck();
  Logger.debug(functionName, "Environment check result: $isEnvOk");

  if (!isEnvOk) {
    Logger.error(
      functionName,
      "❌ Environment check failed. Exiting application.",
    );
    exit(1);
  }

  Logger.info(functionName, "✅ Environment check passed");

  // ============== SESSION CHECK =============== //
  Logger.info(functionName, "🔐 Checking user session...");
  bool isAuthenticated = await Startup.sessionCheck();
  Logger.debug(
    functionName,
    "Session check result: isAuthenticated = $isAuthenticated",
  );

  if (isAuthenticated) {
    Logger.info(functionName, "👤 User is authenticated");

    // ============ LOCAL NOTIFICATION ========//
    Logger.info(functionName, "📱 Checking FCM token...");
    bool isFcmTokenOk = await Startup.checkFCMToken();
    Logger.debug(functionName, "FCM token check result: $isFcmTokenOk");

    if (!isFcmTokenOk) {
      Logger.error(functionName, "❌ FCM token invalid. Forcing re-login...");

      isAuthenticated = false;
      Logger.debug(functionName, "Mutating isAuthenticated: true → false");

      await SharedPreference.clearLocalStorageAll();
      Logger.info(
        functionName,
        "🧹 Cleared all local storage due to invalid FCM token",
      );
    }

    Logger.debug(
      functionName,
      "🕐 Getting user timezone for authenticated user",
    );
    // ============ TIMEZONE INIT ============//
    Startup.getTimezone();
    Logger.info(functionName, "✅ Timezone initialized for authenticated user");
  } else {
    Logger.warning(
      functionName,
      "⚠️ User not authenticated. Skipping FCM check until login.",
    );
  }

  Logger.info(
    functionName,
    "🛣️ Initializing app router with isAuthenticated: $isAuthenticated",
  );
  final appRouter = AppRouter(isAuthenticated: isAuthenticated);
  Logger.info(functionName, "✅ App router initialized");

  // ===== Buat instance ResetPasswordLogic =====
  Logger.info(functionName, "🔧 Creating ResetPasswordLogic instance...");
  final resetPasswordLogic = ResetPasswordLogic(
    popupInfoLogic: PopupInfoLogic(),
    onNavigateToLogin: () {
      Logger.debug(
        "ResetPasswordLogic",
        "🔄 Navigating to login page via callback",
      );
      appRouter.router.go('/login');
    },
  );
  Logger.info(functionName, "✅ ResetPasswordLogic instance created");

  // Deep link handler
  Logger.info(functionName, "🔗 Initializing deep link handling...");
  final AppLinks appLinks = AppLinks();
  Logger.info(functionName, "✅ AppLinks instance created");

  Logger.info(functionName, "🔍 Getting initial deep link...");
  final Uri? initialUri = await appLinks.getInitialLink();
  Logger.debug(functionName, "Initial deep link URI: $initialUri");

  Logger.info(functionName, "🔄 Handling initial URI with ResetPasswordLogic");
  resetPasswordLogic.HandleIncomingUri(
    initialUri,
    appRouter.router,
    resetPasswordLogic,
  );

  Logger.info(functionName, "👂 Setting up deep link stream listener...");
  appLinks.uriLinkStream.listen((Uri? uri) {
    Logger.debug(functionName, "📨 Received deep link URI: $uri");
    Logger.info(
      functionName,
      "🔄 Handling incoming URI with ResetPasswordLogic",
    );
    resetPasswordLogic.HandleIncomingUri(
      uri,
      appRouter.router,
      resetPasswordLogic,
    );
  });
  Logger.info(functionName, "✅ Deep link listener configured");

  Logger.info(functionName, "🎬 Starting application with MultiProvider...");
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
  Logger.info(functionName, "✅ Application started successfully");
}

// main.dart``
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  final className = "[MyApp]";
  final GoRouter router;

  const MyApp({required this.router, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PopupInfoLogic()),
        ChangeNotifierProvider(create: (_) => PopupConfirmLogic()),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            theme: ThemeData(fontFamily: 'Poppins'),
            builder: (context, child) {
              return LoadingSpinnerUi(
                child: Stack(
                  children: [
                    child ?? const SizedBox.shrink(),
                    const PopupInfoUi(),
                    const PopupConfirmUi(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
