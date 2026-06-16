// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/enums.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _keyThemeMode = 'pref_theme_mode';
  static const String _keyFontScale = 'pref_font_scale';
  static const String _keyHighContrast = 'pref_high_contrast';
  static const String _keyReduceMotion = 'pref_reduce_motion';

  AppThemeMode _themeMode = AppThemeMode.system;
  double _fontScale = 1.0;
  bool _highContrast = false;
  bool _reduceMotion = false;

  AppThemeMode get themeMode => _themeMode;
  double get fontScale => _fontScale;
  bool get highContrast => _highContrast;
  bool get reduceMotion => _reduceMotion;

  ThemeMode get materialThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  // ── Carrega preferências salvas ───────────────────────────────────────────

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeStr = prefs.getString(_keyThemeMode) ?? 'system';
    _themeMode = AppThemeMode.values.firstWhere(
      (e) => e.name == themeModeStr,
      orElse: () => AppThemeMode.system,
    );
    _fontScale = prefs.getDouble(_keyFontScale) ?? 1.0;
    _highContrast = prefs.getBool(_keyHighContrast) ?? false;
    _reduceMotion = prefs.getBool(_keyReduceMotion) ?? false;
    notifyListeners();
  }

  // ── Alterar tema ──────────────────────────────────────────────────────────

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode.name);
  }

  // ── Alterar escala de fonte ───────────────────────────────────────────────
  // Valores: 0.8 (menor), 1.0 (normal), 1.2 (grande), 1.4 (muito grande)

  Future<void> setFontScale(double scale) async {
    final clamped = scale.clamp(0.8, 1.6);
    if (_fontScale == clamped) return;
    _fontScale = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontScale, clamped);
  }

  // ── Alto contraste ────────────────────────────────────────────────────────

  Future<void> setHighContrast(bool value) async {
    if (_highContrast == value) return;
    _highContrast = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHighContrast, value);
  }

  // ── Reduzir animações ─────────────────────────────────────────────────────

  Future<void> setReduceMotion(bool value) async {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyReduceMotion, value);
  }

  // ── Label do tema atual ───────────────────────────────────────────────────

  String get themeModeLabel {
    switch (_themeMode) {
      case AppThemeMode.light:
        return 'Claro';
      case AppThemeMode.dark:
        return 'Escuro';
      case AppThemeMode.system:
        return 'Sistema';
    }
  }

  // ── Label da escala de fonte ──────────────────────────────────────────────

  String get fontScaleLabel {
    if (_fontScale <= 0.85) return 'Pequeno';
    if (_fontScale <= 1.05) return 'Normal';
    if (_fontScale <= 1.25) return 'Grande';
    if (_fontScale <= 1.45) return 'Muito Grande';
    return 'Máximo';
  }
}
