// lib/core/utils/sharedfPreference.dart
import 'dart:convert';

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreference {
  static const className = "[SharedPreference]";

  static Future<dynamic> getLocalStorage(String key) async {
    const fn = "getLocalStorage";
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.get(key);
      Logger.debug("$className", "$fn - Key: $key => $value");
      return value;
    } catch (e) {
      Logger.error("$className", "$fn - Error: $e");
      return null;
    }
  }

  static Future<void> setLocalStorage(String key, dynamic value) async {
    const fn = "setLocalStorage";
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is List<String>) {
        await prefs.setStringList(key, value);
      } else if (value is Map || value is List) {
        await prefs.setString(key, jsonEncode(value));
      } else {
        Logger.warning("$className", "$fn - Unsupported type for key: $key");
        return;
      }
      Logger.debug("$className", "$fn - Saved: $key = $value");
    } catch (e) {
      Logger.error("$className", "$fn - Error: $e");
    }
  }

  static Future<void> clearLocalStorageAll() async {
    const fn = "clearLocalStorageAll";
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      Logger.debug("$className", "$fn - All local storage cleared");
    } catch (e) {
      Logger.error("$className", "$fn - Error: $e");
    }
  }

  static Future<void> deleteLocalStorage(String key) async {
    const fn = "deleteLocalStorage";
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
      Logger.debug("$className", "$fn - Removed key: $key");
    } catch (e) {
      Logger.error("$className", "$fn - Error: $e");
    }
  }
}

/* 
  @hunterKiller
  contoh penggunaan: 
    await SharedPreference.clearLocalStorageAll();
    await SharedPreference.deleteLocalStorage("accessToken");
 */
