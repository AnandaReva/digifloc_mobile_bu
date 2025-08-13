// lib/globalVar.dart

import 'dart:ui';

import 'package:go_router/go_router.dart';

class GlobalVar {
  static final GlobalVar _instance = GlobalVar._internal();
  factory GlobalVar() => _instance;
  GlobalVar._internal();

  //====================== DATA INSTANCE ========================//
  // !!NOTE: Data intance hanndle dengan hati2 gunakan setter getter

  static GoRouter? _router;

  // Getter & Setter
  static String _resetToken = "";
  static String get resetToken => _resetToken;

  static set resetToken(String value) => _resetToken = value;

  static GoRouter? get router => _router;
  static set router(GoRouter? value) => _router = value;

  static int _currPondId = 0;
  static int get currPondId => _currPondId;

  static set currPondId(int value) => _currPondId = value;

  // !!!NOTE: Semua warna-warna, ukuran font dll taruh disini , statc saja tidak perlu setter geter
  //====================== UI CONST ========================//

  

  // --- WARNA UTAMA ---
  static const Color primaryColor = Color(0xFF33A6E2); // Biru Google
  static const Color secondaryColor = Color(0xFF007CB5); // Biru tua
  static const Color dangerColor = Color(0xFFEA4335); // Merah Google
  static const Color warningColor = Color(0xFFFBBC05); // Kuning Google
  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF202124); // Hitam gelap
  static const Color textSecondary = Color(0xFF5F6368); // Abu teks
  static const Color nonActiveColor = Color.fromRGBO(158, 158, 158, 1); // Abu teks lebih terang

  // --- UKURAN FONT ---
  static const double fontSizeSmall = 12.0;
  static const double fontSizeRegular = 14.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 20.0;
  static const double fontSizeTitle = 24.0;

  // --- FONT TY

  // --- PADDING & MARGIN ---
  static const double paddingSmall = 8.0;
  static const double paddingRegular = 12.0;
  static const double paddingLarge = 16.0;
  static const double paddingXL = 24.0;

  // --- BORDER RADIUS ---
  static const double radiusSmall = 6.0;
  static const double radiusRegular = 10.0;
  static const double radiusLarge = 16.0;

  // --- sensor limit for warning ---
  static const double phUpperLimit = 8.5;
  static const double phLowerLimit = 6.5;
  static const double temperatureUpperLimit = 36.0;
  static const double temperatureLowerLimit = 26.0;
  static const double feedCapacityLowerLimit = 2.0;

  static var appVersion;



  static void clearGlobalVar() {
    // _router = null;
    _resetToken = "";
    _currPondId = 0;
  }
}


/* 
    @hunterkiller
    call exp:  
    GlobalVar.data.userId = "123";
    GlobalVar.data.isLoggedIn = true;
    
    final router = GlobalVar.router;
 */