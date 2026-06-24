import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  Locale _locale = const Locale('ja');
  Locale get locale => _locale;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  // 支持的语言列表
  static const List<Map<String, String>> languages = [
    {'code': 'ja', 'name': '日本語'},
    {'code': 'zh', 'name': '中文简体'},
    {'code': 'en', 'name': 'English'},
    {'code': 'vi', 'name': 'Tiếng Việt'},
    {'code': 'th', 'name': 'ภาษาไทย'},
    {'code': 'id', 'name': 'Bahasa Indonesia'},
    {'code': 'ne', 'name': 'नेपाली'},
  ];

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language') ?? 'ja';
    _locale = Locale(langCode);
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _locale = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', code);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }
}