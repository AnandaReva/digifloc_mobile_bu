// lib/utils/utils.dart

import 'dart:math';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Utils {
  /// Generate random alphanumeric string
  static String randomString(int length, {bool useFullCharset = false}) {
    if (length <= 0) throw ArgumentError('Length must be greater than 0');

    const lowercaseChars = 'abcdefghijklmnopqrstuvwxyz';
    const fullChars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

    final chars = useFullCharset ? fullChars : lowercaseChars;
    final rand = Random.secure();

    final result = List.generate(
      length,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();

    Logger.debug("[Utils] - randomString - Generated string: $result");
    return result;
  }

  /// Generate random number with specific length
  static int randomNumber(int length) {
    if (length <= 0) throw ArgumentError('Length must be greater than 0');
    const digits = '0123456789';
    final rand = Random.secure();
    final numberStr = List.generate(
      length,
      (_) => digits[rand.nextInt(digits.length)],
    ).join();
    final result = int.parse(numberStr);

    Logger.debug("[Utils] - randomNumber - Generated number: $result");
    return result;
  }

  /// Deep sort nested map or list
  static dynamic deepSortObject(dynamic input) {
    Logger.debug("[Utils] - deepSortObject - Sorting object...");
    if (input is List) {
      return input.map(deepSortObject).toList();
    } else if (input is Map) {
      final sortedKeys = input.keys.toList()..sort();
      final result = <String, dynamic>{};
      for (var key in sortedKeys) {
        result[key.toString()] = deepSortObject(input[key]);
      }
      Logger.debug("[Utils] - deepSortObject - Sorted Map: $result");
      return result; // Sekarang pasti Map<String, dynamic>
    }

    return input;
  }

  /// Convert epoch (seconds) to readable date
  static String epochToDate(int? epoch) {
    if (epoch == null || epoch <= 0) return '-';
    final date = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
    final formatted = DateFormat('dd/MM/yyyy HH:mm', 'id_ID').format(date);

    Logger.info("[Utils] - epochToDate - Converted $epoch to $formatted");
    return formatted;
  }

  /// Convert DateTime or string date to epoch (seconds)
  static int? dateToEpoch(dynamic input) {
    try {
      DateTime date;
      if (input is DateTime) {
        date = input;
      } else if (input is String) {
        date = DateTime.parse(input);
      } else {
        Logger.warning(
          "[Utils] - dateToEpoch - Unsupported input type: ${input.runtimeType}",
        );
        return null;
      }
      final epoch = date.millisecondsSinceEpoch ~/ 1000;
      Logger.info("[Utils] - dateToEpoch - Converted $input to epoch: $epoch");
      return epoch;
    } catch (e) {
      Logger.error("[Utils] - dateToEpoch - Error converting date: $e");
      return null;
    }
  }

  static String? getEnv(
    String key, {
    String? defaultValue,
    bool required = false,
  }) {
    try {
      final value = dotenv.env[key];
      if (required && (value == null || value.trim().isEmpty)) {
        throw Exception(
          'Environment variable "$key" is required but not set or empty.',
        );
      }
      return value ?? defaultValue;
    } catch (e) {
      Logger.error(
        "[Utils] - getEnv - Error reading env var $key: ${e.toString()}",
      );
      if (required) rethrow;
      return null;
    }
  }

  static Map<String, dynamic> normalizePayload(dynamic data) {
    if (data is Map) {
      return data.map((key, value) {
        if (value is Map) {
          return MapEntry(key.toString(), normalizePayload(value));
        } else if (value is List) {
          return MapEntry(
            key.toString(),
            value.map((e) => e is Map ? normalizePayload(e) : e).toList(),
          );
        } else {
          return MapEntry(key.toString(), value);
        }
      });
    }
    return {};
  }
}

/* 
  @hunterkiller
  call ex: 
  final randomStr = Utils.randomString(10);
  final randomInt = Utils.randomNumber(6);

  final dateStr = Utils.epochToDate(1722086400);
  final epoch = Utils.dateToEpoch('2025-07-27 08:00:00');

  final sorted = Utils.deepSortObject({
    "b": 1,
    "a": {"z": 3, "y": 2}
  });
 */
