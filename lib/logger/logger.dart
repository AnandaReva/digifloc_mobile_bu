// lib/logger/logger.dart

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

  static void _log(LogLevel level, String name, Object? message) {
    if (level.priority < currentLevel.priority) return;

    final timestamp = _getDateTime();
    final msgContent = message?.toString() ?? 'null';
    final appName = AppInfo.getAppName;   
    final appVersion = AppInfo.getAppVersion;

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