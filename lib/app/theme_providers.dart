import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Available accent color options for the app's theme.
enum AppAccentColor {
  deepPurple,
  teal,
  amber,
}

Color seedColorForAccent(AppAccentColor accent) {
  switch (accent) {
    case AppAccentColor.deepPurple:
      return Colors.deepPurple;
    case AppAccentColor.teal:
      return Colors.teal;
    case AppAccentColor.amber:
      return Colors.amber;
  }
}

/// Global provider controlling the app's [ThemeMode].
///
/// Defaults to [ThemeMode.system] so the app follows the OS setting until
/// the user explicitly toggles a preference in Settings.
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system;
});

/// Global provider for the current accent color.
final accentColorProvider = StateProvider<AppAccentColor>((ref) {
  return AppAccentColor.deepPurple;
});

/// Global provider for the app-wide font size scale factor.
///
/// 1.0 is the default Material size, values like 0.9 / 1.1 slightly shrink or
/// grow text while keeping the relative scale consistent.
final fontScaleProvider = StateProvider<double>((ref) {
  return 1.0;
});
