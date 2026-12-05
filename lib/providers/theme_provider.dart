import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Pengaturan tampilan & bahasa yang disimpan di shared_preferences
class ThemeProvider extends ChangeNotifier {
  static const String _prefColorPreset = 'color_preset';
  static const String _prefFontFamily = 'font_family';
  static const String _prefFontScale = 'font_scale';
  static const String _prefLanguage = 'app_language';

  ThemeMode _mode = ThemeMode.light;
  AppColorPreset _preset = AppColorPreset.emerald;
  AppFontOption _font = AppFontOption.plusJakarta;
  AppFontScaleOption _fontScale = AppFontScaleOption.normal;
  String _languageCode = 'id';

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;
  AppColorPreset get preset => _preset;
  AppFontOption get font => _font;
  AppFontScaleOption get fontScale => _fontScale;
  String get languageCode => _languageCode;
  bool get isEnglish => _languageCode == 'en';
  Locale get locale =>
      isEnglish ? const Locale('en', 'US') : const Locale('id', 'ID');

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(AppConstants.prefDarkMode) ?? false;
      _mode = dark ? ThemeMode.dark : ThemeMode.light;
      _preset = AppColorPreset.fromId(prefs.getString(_prefColorPreset));
      _font = AppFontOption.fromId(prefs.getString(_prefFontFamily));
      _fontScale = AppFontScaleOption.fromId(prefs.getString(_prefFontScale));
      _languageCode = prefs.getString(_prefLanguage) == 'en' ? 'en' : 'id';
      Intl.defaultLocale = isEnglish ? 'en_US' : 'id_ID';
      notifyListeners();
    } catch (_) {
      // Abaikan: gunakan pengaturan bawaan
    }
  }

  Future<void> setDark(bool dark) async {
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _saveBool(AppConstants.prefDarkMode, dark);
  }

  Future<void> setColorPreset(AppColorPreset preset) async {
    _preset = preset;
    notifyListeners();
    await _saveString(_prefColorPreset, preset.id);
  }

  Future<void> setFont(AppFontOption font) async {
    _font = font;
    notifyListeners();
    await _saveString(_prefFontFamily, font.id);
  }

  Future<void> setFontScale(AppFontScaleOption scale) async {
    _fontScale = scale;
    notifyListeners();
    await _saveString(_prefFontScale, scale.id);
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code == 'en' ? 'en' : 'id';
    Intl.defaultLocale = isEnglish ? 'en_US' : 'id_ID';
    notifyListeners();
    await _saveString(_prefLanguage, _languageCode);
  }

  Future<void> resetAll() async {
    _mode = ThemeMode.light;
    _preset = AppColorPreset.emerald;
    _font = AppFontOption.plusJakarta;
    _fontScale = AppFontScaleOption.normal;
    _languageCode = 'id';
    Intl.defaultLocale = 'id_ID';
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.prefDarkMode);
      await prefs.remove(_prefColorPreset);
      await prefs.remove(_prefFontFamily);
      await prefs.remove(_prefFontScale);
      await prefs.remove(_prefLanguage);
    } catch (_) {}
  }

  Future<void> _saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> _saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }
}
