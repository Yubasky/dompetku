import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

/// Mode tema (light/dark) yang disimpan di shared_preferences
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(AppConstants.prefDarkMode) ?? false;
      _mode = dark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (_) {
      // Abaikan: pakai tema terang
    }
  }

  Future<void> setDark(bool dark) async {
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefDarkMode, dark);
    } catch (_) {
      // Gagal menyimpan tidak fatal
    }
  }
}
