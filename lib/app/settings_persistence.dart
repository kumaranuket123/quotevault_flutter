import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quotevault/app/theme_providers.dart';

class AppSettingsPersistence {
  static const _keyThemeMode = 'settings_theme_mode';
  static const _keyAccentColor = 'settings_accent_color';
  static const _keyFontScale = 'settings_font_scale';

  const AppSettingsPersistence._();

  static Future<void> save({
    ThemeMode? themeMode,
    AppAccentColor? accentColor,
    double? fontScale,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (themeMode != null) {
      await prefs.setString(_keyThemeMode, _encodeThemeMode(themeMode));
    }
    if (accentColor != null) {
      await prefs.setString(_keyAccentColor, _encodeAccent(accentColor));
    }
    if (fontScale != null) {
      await prefs.setDouble(_keyFontScale, fontScale);
    }
  }

  static Future<InitialSettings> loadInitial({
    Map<String, dynamic>? userMetadata,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final metadata = userMetadata ?? <String, dynamic>{};

    final themeMode = _decodeThemeMode(
      prefs.getString(_keyThemeMode) ?? metadata['theme_mode'] as String?,
    );

    final accentColor = _decodeAccent(
      prefs.getString(_keyAccentColor) ?? metadata['accent_color'] as String?,
    );

    final fontScale = prefs.getDouble(_keyFontScale) ??
        (metadata['font_scale'] is num
            ? (metadata['font_scale'] as num).toDouble()
            : 1.0);

    return InitialSettings(
      themeMode: themeMode,
      accentColor: accentColor,
      fontScale: fontScale,
    );
  }

  static Map<String, dynamic> toMetadata({
    required ThemeMode themeMode,
    required AppAccentColor accentColor,
    required double fontScale,
  }) {
    return {
      'theme_mode': _encodeThemeMode(themeMode),
      'accent_color': _encodeAccent(accentColor),
      'font_scale': fontScale,
    };
  }

  static String _encodeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  static ThemeMode _decodeThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String _encodeAccent(AppAccentColor accent) {
    switch (accent) {
      case AppAccentColor.deepPurple:
        return 'deep_purple';
      case AppAccentColor.teal:
        return 'teal';
      case AppAccentColor.amber:
        return 'amber';
    }
  }

  static AppAccentColor _decodeAccent(String? value) {
    switch (value) {
      case 'teal':
        return AppAccentColor.teal;
      case 'amber':
        return AppAccentColor.amber;
      case 'deep_purple':
      default:
        return AppAccentColor.deepPurple;
    }
  }
}

class InitialSettings {
  const InitialSettings({
    required this.themeMode,
    required this.accentColor,
    required this.fontScale,
  });

  final ThemeMode themeMode;
  final AppAccentColor accentColor;
  final double fontScale;
}
