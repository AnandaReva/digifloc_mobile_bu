// lib/core/utils/logger.dart
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';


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
    final appName = AppConstants.appName;
    final appVersion = AppConstants.appVersion;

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
