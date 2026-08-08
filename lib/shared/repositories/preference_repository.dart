import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight, schema-free settings storage (Chat 09, extended Chat 11
/// with Profile fields and the onboarding-completed flag).
///
/// This intentionally does NOT add a Drift table -- see Rule 22.
class PreferenceRepository {
  PreferenceRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'pref_theme_mode';
  static const _landingPageKey = 'pref_landing_page';
  static const _reducedMotionKey = 'pref_reduced_motion';
  static const _compactModeKey = 'pref_compact_mode';
  static const _profileNameKey = 'pref_profile_name';
  static const _profilePhotoPathKey = 'pref_profile_photo_path';
  static const _onboardingCompletedKey = 'pref_onboarding_completed';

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

  String getProfileName() => _prefs.getString(_profileNameKey) ?? '';

  Future<void> setProfileName(String name) async {
    await _prefs.setString(_profileNameKey, name);
  }

  String? getProfilePhotoPath() => _prefs.getString(_profilePhotoPathKey);

  Future<void> setProfilePhotoPath(String? path) async {
    if (path == null) {
      await _prefs.remove(_profilePhotoPathKey);
    } else {
      await _prefs.setString(_profilePhotoPathKey, path);
    }
  }

  bool getHasCompletedOnboarding() =>
      _prefs.getBool(_onboardingCompletedKey) ?? false;

  Future<void> setHasCompletedOnboarding(bool value) async {
    await _prefs.setBool(_onboardingCompletedKey, value);
  }
}