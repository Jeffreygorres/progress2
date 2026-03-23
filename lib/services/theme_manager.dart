import 'package:flutter/material.dart';

enum BlynkThemeMode { defaultDark, light, gamer }

class ThemeManager extends ChangeNotifier {
  static final ThemeManager _instance = ThemeManager._();
  factory ThemeManager() => _instance;
  ThemeManager._();

  BlynkThemeMode _mode = BlynkThemeMode.defaultDark;
  BlynkThemeMode get mode => _mode;

  void setTheme(BlynkThemeMode m) {
    _mode = m;
    notifyListeners();
  }
}