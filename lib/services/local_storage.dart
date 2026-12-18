import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();
  Future<List<Map<String, dynamic>>> readList(String key) async {
    final value = (await _prefs).getString(key);
    if (value == null) return [];
    try {
      return (jsonDecode(value) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await (await _prefs).setString(key, jsonEncode(value));
  }

  Future<String?> readString(String key) async => (await _prefs).getString(key);
  Future<void> writeString(String key, String value) async {
    await (await _prefs).setString(key, value);
  }

  Future<void> remove(String key) async {
    await (await _prefs).remove(key);
  }
}
