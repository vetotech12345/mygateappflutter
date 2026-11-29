import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Lightweight, non-sensitive local settings.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  bool get onboardingSeen => _prefs.getBool(PreferenceKeys.onboardingSeen) ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool(PreferenceKeys.onboardingSeen, true);

  ThemeMode get themeMode {
    final value = _prefs.getString(PreferenceKeys.themeMode);
    return ThemeMode.values.firstWhere((m) => m.name == value, orElse: () => ThemeMode.system);
  }

  Future<void> setThemeMode(ThemeMode mode) => _prefs.setString(PreferenceKeys.themeMode, mode.name);

  /// `en` or `hi`; `null` follows the phone's language.
  String? get languageCode => _prefs.getString(PreferenceKeys.languageCode);

  Future<void> setLanguageCode(String? code) =>
      code == null ? _prefs.remove(PreferenceKeys.languageCode) : _prefs.setString(PreferenceKeys.languageCode, code);

  String? get lastMobile => _prefs.getString(PreferenceKeys.lastMobile);
  Future<void> setLastMobile(String mobile) => _prefs.setString(PreferenceKeys.lastMobile, mobile);

  /// Society the user picked when they belong to several. Only an id: the
  /// backend validates it against the user's memberships on every request.
  String? get selectedSocietyId => _prefs.getString(PreferenceKeys.selectedSocietyId);

  Future<void> setSelectedSocietyId(String? societyId) => societyId == null
      ? _prefs.remove(PreferenceKeys.selectedSocietyId)
      : _prefs.setString(PreferenceKeys.selectedSocietyId, societyId);

  /// Removes everything tied to the signed-in user. Device-level settings
  /// (onboarding, theme) are kept.
  Future<void> clearUserData() async {
    await _prefs.remove(PreferenceKeys.lastMobile);
    await _prefs.remove(PreferenceKeys.selectedSocietyId);
  }
}
