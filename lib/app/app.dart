import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quotevault/app/theme_providers.dart';
import 'package:quotevault/features/auth/presentation/auth_gate.dart';

/// Root widget for the QuoteVault application.
///
/// Keeps app-wide configuration (theme, navigation) separate from
/// feature-specific widgets, following the structure in WARP.md.
class QuoteVaultApp extends ConsumerWidget {
  const QuoteVaultApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);
    final fontScale = ref.watch(fontScaleProvider);

    final seedColor = seedColorForAccent(accent);

    // Build distinct light and dark color schemes so surfaces and scaffold
    // backgrounds update correctly when switching modes.
    final lightColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );

    final lightTheme = ThemeData(
      colorScheme: lightColorScheme,
      useMaterial3: true,
    );

    final darkTheme = ThemeData(
      colorScheme: darkColorScheme,
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'QuoteVault',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      home: const AuthGate(),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaleFactor: fontScale,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
