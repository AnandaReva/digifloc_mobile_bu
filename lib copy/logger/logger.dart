/* // lib/logger/logger.dart

import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:digifloc_mobile_service/config/appInfo.dart';

enum LogLevel {
  debug(1),
  info(2),
  warning(3),
  error(4),
  critical(5);

  final int priority;
  const LogLevel(this.priority);
}

class Logger {
  static LogLevel currentLevel = LogLevel.debug;

  static String _getDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
    return formatter.format(now);
  }

  /*   static void _log(LogLevel level, String name, Object? message) {
    if (level.priority < currentLevel.priority) return;

    final timestamp = _getDateTime();
    final msgContent = message?.toString() ?? 'null';
    final appName = AppInfo.getAppName;   
    final appVersion = AppInfo.getAppVersion;

    print(
      '[$timestamp] - $appName - ${level.name.toUpperCase()} - $appVersion - $name - $msgContent',
    );
  } */

  static void _log(LogLevel level, String name, Object? message) {
    if (level.priority < currentLevel.priority) return;

    final timestamp = _getDateTime();
    final appName = AppInfo.getAppName;
    final appVersion = AppInfo.getAppVersion;

    // Jika message bukan String, paksa stringify
    String msgContent;
    if (message == null) {
      msgContent = 'null';
    } else if (message is String) {
      msgContent = message;
    } else {
      try {
        msgContent = jsonEncode(message);
      } catch (_) {
        // fallback jika jsonEncode gagal
        msgContent = message.toString();
      }
    }

    print(
      '[$timestamp] - $appName - ${level.name.toUpperCase()} - $appVersion - $name - $msgContent',
    );
  }

  static void debug(String name, [Object? message = '']) {
    _log(LogLevel.debug, name, message);
  }

  static void info(String name, [Object? message = '']) {
    _log(LogLevel.info, name, message);
  }

  static void warning(String name, [Object? message = '']) {
    _log(LogLevel.warning, name, message);
  }

  static void error(String name, [Object? message = '']) {
    _log(LogLevel.error, name, message);
  }

  static void critical(String name, [Object? message = '']) {
    _log(LogLevel.critical, name, message);
  }
}

/* 
  @hunterrkiller
  call exp: Logger.info("Main - Status", "App started");

 */
 */

import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:digifloc_mobile_service/config/appInfo.dart';

enum LogLevel {
  debug(1),
  info(2),
  warning(3),
  error(4),
  critical(5);

  final int priority;
  const LogLevel(this.priority);
}

class Logger {
  static LogLevel currentLevel = LogLevel.debug;

  static String _getDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
    return formatter.format(now);
  }

  static void _log(LogLevel level, String name, List<Object?> messages) {
    if (level.priority < currentLevel.priority) return;

    final timestamp = _getDateTime();
    final appName = AppInfo.getAppName;
    final appVersion = AppInfo.getAppVersion;

    // Gabungkan semua message jadi satu string, stringify jika bukan String
    String msgContent = messages
        .map((m) {
          if (m == null) return 'null';
          if (m is String) return m;
          try {
            return jsonEncode(m);
          } catch (_) {
            return m.toString();
          }
        })
        .join(' ');

    print(
      '[$timestamp] - $appName - ${level.name.toUpperCase()} - $appVersion - $name - $msgContent',
    );
  }

  // Methods log menerima variable arguments
  static void debug(
    String name, [
    Object? message1,
    Object? message2,
    Object? message3,
    Object? message4,
    Object? message5,
  ]) {
    _log(
      LogLevel.debug,
      name,
      [
        message1,
        message2,
        message3,
        message4,
        message5,
      ].where((m) => m != null).toList(),
    );
  }

  static void info(
    String name, [
    Object? message1,
    Object? message2,
    Object? message3,
    Object? message4,
    Object? message5,
  ]) {
    _log(
      LogLevel.info,
      name,
      [
        message1,
        message2,
        message3,
        message4,
        message5,
      ].where((m) => m != null).toList(),
    );
  }

  static void warning(
    String name, [
    Object? message1,
    Object? message2,
    Object? message3,
    Object? message4,
    Object? message5,
  ]) {
    _log(
      LogLevel.warning,
      name,
      [
        message1,
        message2,
        message3,
        message4,
        message5,
      ].where((m) => m != null).toList(),
    );
  }

  static void error(
    String name, [
    Object? message1,
    Object? message2,
    Object? message3,
    Object? message4,
    Object? message5,
  ]) {
    _log(
      LogLevel.error,
      name,
      [
        message1,
        message2,
        message3,
        message4,
        message5,
      ].where((m) => m != null).toList(),
    );
  }

  static void critical(
    String name, [
    Object? message1,
    Object? message2,
    Object? message3,
    Object? message4,
    Object? message5,
  ]) {
    _log(
      LogLevel.critical,
      name,
      [
        message1,
        message2,
        message3,
        message4,
        message5,
      ].where((m) => m != null).toList(),
    );
  }
}
