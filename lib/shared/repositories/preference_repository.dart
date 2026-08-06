import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight, schema-free settings storage (Chat 09).
///
/// This intentionally does NOT add a Drift table, even though earlier
/// roadmap notes said "Preference table." Same reasoning as
/// CategoryRepository (Chat 02): there's no User entity in this project
/// to key a relational Preference row against, and none of these values
/// need relational querying. SharedPreferences gets it working today
/// without a schema migration + build_runner step. See Master Plan
/// Rule 22.
class PreferenceRepository {
  PreferenceRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'pref_theme_mode';
  static const _landingPageKey = 'pref_landing_page';
  static const _reducedMotionKey = 'pref_reduced_motion';
  static const _compactModeKey = 'pref_compact_mode';

  static const String defaultLandingPage = '/';

  ThemeMode getThemeMode() {
    switch (_prefs.getString(_themeModeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_themeModeKey, value);
  }

  String getDefaultLandingPage() {
    return _prefs.getString(_landingPageKey) ?? defaultLandingPage;
  }

  Future<void> setDefaultLandingPage(String path) async {
    await _prefs.setString(_landingPageKey, path);
  }

  bool getReducedMotion() => _prefs.getBool(_reducedMotionKey) ?? false;

  Future<void> setReducedMotion(bool value) async {
    await _prefs.setBool(_reducedMotionKey, value);
  }

  bool getCompactMode() => _prefs.getBool(_compactModeKey) ?? false;

  Future<void> setCompactMode(bool value) async {
    await _prefs.setBool(_compactModeKey, value);
  }
}