// lib/utils/sharedPreference.dart

// lib/utils/sharedPreference.dart

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';

class SharedPreference {
  static Future<dynamic> getLocalStorage(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.get(key);
      Logger.debug('getLocalStorage', 'Key: $key => $value');
      return value;
    } catch (e) {
      Logger.error('getLocalStorage', 'Error: $e');
      return null;
    }
  }

  static Future<void> setLocalStorage(String key, dynamic value) async {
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
        Logger.warning('setLocalStorage', 'Unsupported type for key: $key');
      }
      Logger.debug('setLocalStorage', 'Saved: $key = $value');
    } catch (e) {
      Logger.error('setLocalStorage', 'Error: $e');
    }
  }

  static Future<void> clearLocalStorageAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      Logger.debug('clearLocalStorageAll', 'All local storage cleared');
    } catch (e) {
      Logger.error('clearLocalStorageAll', 'Error: $e');
    }
  }

  static Future<void> deleteLocalStorage(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
      Logger.debug('deleteLocalStorage', 'Removed key: $key');
    } catch (e) {
      Logger.error('deleteLocalStorage', 'Error: $e');
    }
  }
}


/* 
  @hunterKiller
  call exp: 
    await SharedPreferenceHelper.clearLocalStorageAll();

    await SharedPreferenceHelper.deleteLocalStorage("accessToken");

 */