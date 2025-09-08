// lib/globalVar.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class GlobalVar {
  static final GlobalVar _instance = GlobalVar._internal();
  factory GlobalVar() => _instance;
  GlobalVar._internal();

  //====================== DATA INSTANCE ========================//
  static GoRouter? _router;
  static WebSocket? _ws;

  //====================== POPUP GLOBAL VAR ========================//

  /* ----------- PopUpInfoBox ----------- */
  static bool _popUpInfoBoxVisible = false;

  static String? _status;
  static String? _errorMessage;
  static String? _errorTitle;

  static bool get popUpInfoBoxVisible => _popUpInfoBoxVisible;
  static set popUpInfoBoxVisible(bool value) => _popUpInfoBoxVisible = value;

  static String? get status => _status;
  static set status(String? value) => _status = value;

  static String? get errorMessage => _errorMessage;
  static set errorMessage(String? value) => _errorMessage = value;

  static String? get errorTitle => _errorTitle;
  static set errorTitle(String? value) => _errorTitle = value;

  /* ----------- PopUpConfirmationBox ----------- */

  static bool _popUpConfirmationBoxVisible = false;

  static String? _confirmationTitle;
  static String? _confirmationMessage;
  static String? _confirmationStatus;
  static VoidCallback? onConfirmCallback;
  static VoidCallback? onCancelCallback;

  // Getter dan setter untuk visibility
  static bool get popUpConfirmationBoxVisible => _popUpConfirmationBoxVisible;
  static set popUpConfirmationBoxVisible(bool value) => 
      _popUpConfirmationBoxVisible = value;


  static String? get confirmationTitle => _confirmationTitle;
  static set confirmationTitle(String? value) => _confirmationTitle = value;

 
  static String? get confirmationMessage => _confirmationMessage;
  static set confirmationMessage(String? value) => _confirmationMessage = value;

  
  static String? get confirmationStatus => _confirmationStatus;
  static set confirmationStatus(String? value) => _confirmationStatus = value;


  //====================== ROUTER & WS ========================//
  static GoRouter? get router => _router;
  static set router(GoRouter? value) => _router = value;

  static WebSocket? get ws => _ws;
  static set ws(WebSocket? value) => _ws = value;

  //====================== TOKEN & DATA ========================//
  static String _resetToken = "";
  static String get resetToken => _resetToken;
  static set resetToken(String value) => _resetToken = value;

  static int _currPondId = 0;
  static int get currPondId => _currPondId;
  static set currPondId(int value) => _currPondId = value;

  static String _timeZone = "";
  static String get timeZone => _timeZone;
  static set timeZone(String value) => _timeZone = value;


  //====================== UI CONST ========================//
  static const Color primaryColor = Color(0xFF33A6E2);
  static const Color secondaryColor = Color(0xFF007CB5);
  static const Color dangerColor = Color(0xFFEA4335);
  static const Color warningColor = Color(0xFFFBBC05);
  static const Color backgroundColor = Color(0xFFFCFCFC);
  static const Color textPrimary = Color(0xFF202124);
  static const Color textSecondary = Color(0xFF5F6368);
  static const Color nonActiveColor = Color.fromRGBO(158, 158, 158, 1);

  static const double fontSizeSmall = 12.0;
  static const double fontSizeRegular = 14.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 20.0;
  static const double fontSizeTitle = 24.0;

  static const double paddingSmall = 8.0;
  static const double paddingRegular = 12.0;
  static const double paddingLarge = 16.0;
  static const double paddingXL = 24.0;

  static const double radiusSmall = 6.0;
  static const double radiusRegular = 10.0;
  static const double radiusLarge = 16.0;

  static const double phUpperLimit = 8.5;
  static const double phLowerLimit = 6.5;
  static const double temperatureUpperLimit = 36.0;
  static const double temperatureLowerLimit = 26.0;
  static const double feedCapacityLowerLimit = 2.0;

  static var appVersion;

  static void clearGlobalVar() {
    _resetToken = "";
    _currPondId = 0;
    _status = null;
    _errorMessage = null;
    _errorTitle = null;
    _popUpInfoBoxVisible = false;
  }
}


/* 
    @hunterkiller
    call exp:  
    GlobalVar.data.userId = "123";
    GlobalVar.data.isLoggedIn = true;
    
    final router = GlobalVar.router;
 */