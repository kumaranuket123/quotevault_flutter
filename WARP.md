# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

QuoteVault is a Flutter application for discovering, collecting, and personalizing quotes with user accounts, cloud sync, and daily inspiration (see `README.md`).

Currently, the codebase is close to the default Flutter template: the main entrypoint and app structure are in `lib/main.dart`, and the domain-specific features described in the README (Supabase auth, quote browsing, collections, notifications, widgets) are mostly planned but not yet implemented.

Future Warp agents should:
- Treat the README as the source of truth for intended product features and roadmap.
- Expect the Flutter app structure to evolve under `lib/` (e.g., splitting into feature modules for auth, quotes, collections, settings) even if those directories do not yet exist.

## Common Commands

All commands assume Flutter is installed and available on the PATH.

### Dependency Management

```bash path=null start=null
flutter pub get
```

### Running the App

Run on a connected device or emulator (Android, iOS, web, or desktop depending on your tooling):

```bash path=null start=null
flutter run
```

You can target a specific device or platform with `-d` (e.g., `flutter run -d chrome`).

### Building Release Artifacts

Typical release builds:

```bash path=null start=null
# Android APK
flutter build apk --release

# iOS (requires macOS + Xcode)
flutter build ios --release
```

Adapt build targets as needed (e.g., `flutter build appbundle`, `flutter build web`).

### Static Analysis / Linting

This project is configured with `analysis_options.yaml` to use `flutter_lints`.

Run analyzer:

```bash path=null start=null
flutter analyze
```

### Tests

There is currently no `test/` directory, but Flutter testing is configured via the `flutter_test` dev dependency in `pubspec.yaml`. Once tests are added:

- Run the full test suite:

```bash path=null start=null
flutter test
```

- Run a single test file:

```bash path=null start=null
flutter test test/path_to_file_test.dart
```

## High-Level Architecture

### Flutter App Skeleton

- Entry point: `lib/main.dart` defines `main()` and bootstraps `MyApp`, which creates a `MaterialApp` with a single `home` page (`MyHomePage`).
- Current UI is the standard Flutter counter example with a `Scaffold`, `AppBar`, body `Column`, and `FloatingActionButton` that increments an in-memory counter.
- There is no established state management pattern (e.g., Provider/Bloc/Riverpod) yet; state is held in the `_MyHomePageState` class.

Warp agents adding new features should:
- Keep `main.dart` focused on high-level app wiring (theme, navigation, dependency injection) over time, moving domain logic into separate files under `lib/` (e.g., `lib/features/quotes/`, `lib/features/auth/`).
- Introduce a consistent state management approach as the feature set grows, instead of expanding the single `MyHomePage` widget into a monolith.

### Intended Domain Layers (From README)

The README describes several planned domains that should guide future structure:

- **Authentication & User Accounts** (Supabase Auth)
  - Email/password auth, profile, and session persistence.
  - Expect to centralize auth logic into an auth service/client that wraps Supabase APIs.

- **Quotes, Favorites, and Collections** (Supabase Database)
  - Quote browsing, search, categories, and collections.
  - Plan to separate data (Supabase access), domain models, and presentation (Flutter widgets) instead of mixing them directly in UI code.

- **Daily Quote, Notifications, Widgets**
  - Daily-rotated quote and local notifications, plus a home screen widget.
  - Platform-specific integrations (Android/iOS) will likely live in the platform folders, while scheduling logic and state live in Dart under `lib/`.

- **Personalization & Settings**
  - Theme (dark/light, accents), font size, and persisted settings.
  - Prefer a single source of truth for settings/state that the entire widget tree can read from.

As these domains are implemented, try to keep a clear separation between:
- **Presentation layer** (Flutter widgets and navigation in `lib/`),
- **Domain/services layer** (business logic and Supabase/notification abstractions), and
- **Configuration** (Supabase keys, environment-specific settings), which should be injected and not hardcoded.

## Platform & Tooling Notes

- `pubspec.yaml` defines the Flutter SDK and dependencies; update this file when adding packages and run `flutter pub get` afterward.
- `analysis_options.yaml` enables Flutter lints; favor fixing analyzer warnings rather than disabling rules globally.
- Platform-specific projects (`android/`, `ios/`, etc.) are standard Flutter-generated scaffolding; most feature work should remain in Dart under `lib/` unless you are working on deep platform integration (notifications, widgets, etc.).