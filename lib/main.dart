import 'dart:async';
import 'dart:io';

import 'package:digifloc_mobile_service/core/router/app_router.dart';
import 'package:digifloc_mobile_service/core/startup/startup.dart';
import 'package:digifloc_mobile_service/core/utils/deep_link.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/ui/popup_confirm_ui.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/ui/popup_info_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:digifloc_mobile_service/core/firebase/firebase_messaging_service.dart';
import 'package:digifloc_mobile_service/core/utils/notification_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:app_links/app_links.dart';
import 'package:provider/provider.dart';


Future<void> main() async {
  const functionName = "main";
  Logger.info(functionName, "🚀 Starting application initialization");

  WidgetsFlutterBinding.ensureInitialized();
  Logger.info(
    functionName,
    "✅ WidgetsFlutterBinding.ensureInitialized() completed",
  );

  // ================== Firebase ================== //
  try {
    Logger.info(functionName, "🔥 Initializing Firebase...");
    await Firebase.initializeApp();
    Logger.info(functionName, "✅ Firebase initialized successfully.");

    // Initialize Firebase Messaging Service
    await FirebaseMessagingService().initialize();

    // Initialize Notification Service
    await NotificationService().initialize();
    
  } catch (e, stack) {
    Logger.critical(
      functionName,
      "❌ Failed to initialize Firebase: $e\n$stack",
    );
    exit(1);
  }

  // ================== System UI ================== //
  Logger.info(functionName, "🎨 Configuring system UI...");
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );
  Logger.info(functionName, "✅ System UI configured");

  // ================== Load .env ================== //
  try {
    Logger.info(functionName, "📁 Loading .env file...");
    await dotenv.load(fileName: ".env");
    Logger.info(functionName, "✅ .env loaded successfully.");
  } catch (e) {
    Logger.critical(functionName, "❌ Failed to load .env: $e");
  }

  // ================== Env check ================== //
  Logger.info(functionName, "🔍 Performing environment check...");
  bool isEnvOk = Startup.envCheck();
  Logger.debug(functionName, "Environment check result: $isEnvOk");
  if (!isEnvOk) {
    Logger.error(functionName, "❌ Environment check failed. Exiting.");
    exit(1);
  }
  Logger.info(functionName, "✅ Environment check passed");

  // ================== Create Notification Channel ================== //
  if (Platform.isAndroid) {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'alert_channel', // id
      'Alerts', // title
      description: 'Notifications with custom sound', // description
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('alarm'),
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  // ================== Session check ================== //
  Logger.info(functionName, "🔐 Checking user session...");
  bool isAuthenticated = await Startup.sessionCheck();
  Logger.debug(functionName, "Session check result: $isAuthenticated");

  await Startup.getTimezone();

  if (!isAuthenticated) {
    Logger.warning(
      functionName,
      "⚠️ User not authenticated. Skipping FCM check.",
    );
  } else {
    Logger.info(
      functionName,
      "👤 User is authenticated. Initializing timezone...",
    );
  }
  // ================== FCM Token check ================== //
  if (isAuthenticated) {
    Logger.info(functionName, "📲 Checking FCM token...");
    bool isFCMTokenOk = await Startup.checkFCMToken();
    Logger.debug(functionName, "FCM token check result: $isFCMTokenOk");
    if (!isFCMTokenOk) {
      Logger.error(functionName, "❌ FCM token check failed. Exiting.");
      isAuthenticated = false;
    }
    Logger.info(functionName, "✅ FCM token check passed");
  }

  // ================== Router ================== //
  Logger.info(functionName, "🛣️ Initializing AppRouter...");
  final appRouter = AppRouter(isAuthenticated: isAuthenticated);
  Logger.info(functionName, "✅ AppRouter initialized");

  // ================== Deep link ================== //
  Logger.info(functionName, "🔗 Setting up deep link handling...");
  final AppLinks appLinks = AppLinks();
  Logger.info(functionName, "✅ AppLinks instance created");

  final Uri? initialUri = await appLinks.getInitialLink();

  Logger.debug(functionName, "Initial deep link URI: $initialUri");

  final deepLink = DeepLink();
  deepLink.setupHandlers();
  deepLink.handleIncomingUri(initialUri, appRouter.router);

  Logger.info(functionName, "👂 Deep link listener configured");

  // ================== Run App ================== //
  Logger.info(functionName, "🎬 Starting Flutter app with MultiProvider...");
  runApp(MyApp(router: appRouter.router, initialUri: initialUri));

  Logger.info(functionName, "✅ Flutter app started successfully");
}

// main.dart``
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  final GoRouter router;
  final Uri? initialUri;

  const MyApp({required this.router, this.initialUri, super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Jalankan deep link setelah widget tree siap
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final deepLink = DeepLink();
      deepLink.setupHandlers();
      deepLink.handleIncomingUri(widget.initialUri, widget.router);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PopupInfoLogic()),
        ChangeNotifierProvider(create: (_) => PopupConfirmLogic()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: widget.router,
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
      ),
    );
  }
}
