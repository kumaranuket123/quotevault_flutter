import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:quotevault/app/app.dart';
import 'package:quotevault/app/settings_persistence.dart';
import 'package:quotevault/app/theme_providers.dart';
import 'package:quotevault/core/config/supabase_config.dart';

/// Entry point for the QuoteVault application.
///
/// Initializes Supabase and sets up Riverpod's [ProviderScope] at the
/// root of the widget tree, delegating UI configuration to
/// [QuoteVaultApp] in `lib/app/app.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from the .env file before using Supabase.
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  // Read any existing personalization settings from local storage and,
  // if available, from the current Supabase user profile.
  final user = Supabase.instance.client.auth.currentUser;
  final metadata = user?.userMetadata ?? <String, dynamic>{};
  final initialSettings = await AppSettingsPersistence.loadInitial(
    userMetadata: metadata,
  );

  runApp(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith((ref) => initialSettings.themeMode),
        accentColorProvider.overrideWith((ref) => initialSettings.accentColor),
        fontScaleProvider.overrideWith((ref) => initialSettings.fontScale),
      ],
      child: const QuoteVaultApp(),
    ),
  );
}
