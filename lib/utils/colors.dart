import 'package:flutter/material.dart';
import '../services/theme_manager.dart';

class BK {
  static const _dBg = Color(0xFF0A0E1A);
  static const _dSurface = Color(0xFF111827);
  static const _dCard = Color(0xFF1A2235);
  static const _dBorder = Color(0xFF1E2D45);
  static const _dAccent = Color(0xFF4F8EF7);
  static const _dAccentGlow = Color(0x334F8EF7);
  static const _dPink = Color(0xFFFF4D8D);
  static const _dCyan = Color(0xFF00E5FF);
  static const _dText = Color(0xFFF0F4FF);
  static const _dSub = Color(0xFF8899BB);

  static const _lBg = Color(0xFFF0F4FF);
  static const _lSurface = Color(0xFFFFFFFF);
  static const _lCard = Color(0xFFE8EEF8);
  static const _lBorder = Color(0xFFCBD5E8);
  static const _lAccent = Color(0xFF3A7BF0);
  static const _lAccentGlow = Color(0x333A7BF0);
  static const _lPink = Color(0xFFE8336A);
  static const _lCyan = Color(0xFF0099CC);
  static const _lText = Color(0xFF0D1B3E);
  static const _lSub = Color(0xFF5A6E99);

  static const _gBg = Color(0xFF07000F);
  static const _gSurface = Color(0xFF0D0020);
  static const _gCard = Color(0xFF130030);
  static const _gBorder = Color(0xFF2A005F);
  static const _gAccent = Color(0xFF00FF87);
  static const _gAccentGlow = Color(0x3300FF87);
  static const _gPink = Color(0xFFFF00E5);
  static const _gCyan = Color(0xFF00EEFF);
  static const _gText = Color(0xFFEEFFFF);
  static const _gSub = Color(0xFF7A8EA8);

  static const val = Color(0xFFFF4655);
  static const rblx = Color(0xFF536DFE);
  static const mc = Color(0xFF43A047);
  static const cf = Color(0xFFFF6D00);
  static const lol = Color(0xFFC6A84B);
  static const error = Color(0xFFFF4D4D);
  static const success = Color(0xFF4CAF50);

  static BlynkThemeMode get _m => ThemeManager().mode;

  static Color get bg => _m == BlynkThemeMode.light ? _lBg
      : _m == BlynkThemeMode.gamer ? _gBg : _dBg;
  static Color get surface => _m == BlynkThemeMode.light ? _lSurface
      : _m == BlynkThemeMode.gamer ? _gSurface : _dSurface;
  static Color get card => _m == BlynkThemeMode.light ? _lCard
      : _m == BlynkThemeMode.gamer ? _gCard : _dCard;
  static Color get border => _m == BlynkThemeMode.light ? _lBorder
      : _m == BlynkThemeMode.gamer ? _gBorder : _dBorder;
  static Color get accent => _m == BlynkThemeMode.light ? _lAccent
      : _m == BlynkThemeMode.gamer ? _gAccent : _dAccent;
  static Color get accentGlow => _m == BlynkThemeMode.light ? _lAccentGlow
      : _m == BlynkThemeMode.gamer ? _gAccentGlow : _dAccentGlow;
  static Color get pink => _m == BlynkThemeMode.light ? _lPink
      : _m == BlynkThemeMode.gamer ? _gPink : _dPink;
  static Color get cyan => _m == BlynkThemeMode.light ? _lCyan
      : _m == BlynkThemeMode.gamer ? _gCyan : _dCyan;
  static Color get text => _m == BlynkThemeMode.light ? _lText
      : _m == BlynkThemeMode.gamer ? _gText : _dText;
  static Color get sub => _m == BlynkThemeMode.light ? _lSub
      : _m == BlynkThemeMode.gamer ? _gSub : _dSub;
}