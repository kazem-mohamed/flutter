import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// يحفظ بيانات التطبيق المحلية باستخدام SharedPreferences.
class LocalStorage {
  /// يفتح مخزن البيانات المحلي عند الحاجة.
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();
  /// يقرأ قائمة محفوظة بصيغة JSON، ويرجع قائمة فارغة إذا تعذرت قراءتها.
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

  /// يحوّل القائمة إلى JSON ويحفظها تحت المفتاح المحدد.
  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await (await _prefs).setString(key, jsonEncode(value));
  }

  /// يقرأ قيمة نصية محفوظة أو يرجع null إن لم توجد.
  Future<String?> readString(String key) async => (await _prefs).getString(key);
  /// يحفظ قيمة نصية تحت المفتاح المحدد.
  Future<void> writeString(String key, String value) async {
    await (await _prefs).setString(key, value);
  }

  /// يحذف قيمة محلية عند تسجيل الخروج أو مسح البيانات.
  Future<void> remove(String key) async {
    await (await _prefs).remove(key);
  }
}
