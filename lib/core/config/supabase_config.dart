// Supabase configuration for QuoteVault.
//
// The values are read from a `.env` file (loaded via `flutter_dotenv`) so
// that secrets are not checked into source control.
//
// Create a `.env` file at the project root with, for example:
//
//   SUPABASE_URL=https://your-project.supabase.co
//   SUPABASE_ANON_KEY=your-anon-key-here
import 'package:flutter_dotenv/flutter_dotenv.dart';

String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

bool get isSupabaseConfigured =>
    supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
