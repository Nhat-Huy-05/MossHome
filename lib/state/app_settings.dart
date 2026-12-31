import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lưu bền vững cài đặt hiển thị (Chế độ tối & Cỡ chữ) bằng SharedPreferences.
class AppSettings {
  static const _keyDarkMode = 'moss_dark_mode';
  static const _keyFontSize = 'moss_font_size';

  static final ValueNotifier<bool> darkMode = ValueNotifier<bool>(false);
  static final ValueNotifier<double> fontSize = ValueNotifier<double>(16);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    darkMode.value = prefs.getBool(_keyDarkMode) ?? false;
    fontSize.value = prefs.getDouble(_keyFontSize) ?? 16.0;
  }

  static Future<void> setDarkMode(bool value) async {
    darkMode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  static Future<void> setFontSize(double value) async {
    fontSize.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, value);
  }

  AppSettings._();
}
