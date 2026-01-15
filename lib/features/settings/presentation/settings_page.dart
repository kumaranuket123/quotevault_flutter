import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quotevault/app/settings_persistence.dart';
import 'package:quotevault/app/theme_providers.dart';
import 'package:quotevault/features/auth/application/auth_providers.dart';
import 'package:quotevault/features/profile/presentation/profile_page.dart';

/// Settings screen.
///
/// Exposes personalization (theme, accent color, font size) and placeholders
/// for notifications and account management.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);
    final fontScale = ref.watch(fontScaleProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.dark_mode_outlined),
          title: const Text('Dark mode'),
          subtitle: const Text('Toggle between light and dark theme'),
          value: themeMode == ThemeMode.dark,
          onChanged: (isDark) async {
            final newMode = isDark ? ThemeMode.dark : ThemeMode.light;
            ref.read(themeModeProvider.notifier).state = newMode;

            await _persistAndSync(ref,
              themeMode: newMode,
              accent: accent,
              fontScale: fontScale,
            );
          },
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.palette_outlined),
          title: const Text('Accent color'),
          subtitle: Text(_labelForAccent(accent)),
          trailing: DropdownButton<AppAccentColor>(
            value: accent,
            onChanged: (value) async {
              if (value == null) return;
              ref.read(accentColorProvider.notifier).state = value;
              await _persistAndSync(ref,
                themeMode: themeMode,
                accent: value,
                fontScale: fontScale,
              );
            },
            items: const [
              DropdownMenuItem(
                value: AppAccentColor.deepPurple,
                child: Text('Purple'),
              ),
              DropdownMenuItem(
                value: AppAccentColor.teal,
                child: Text('Teal'),
              ),
              DropdownMenuItem(
                value: AppAccentColor.amber,
                child: Text('Amber'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.text_fields_outlined),
          title: const Text('Font size'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fontScale == 1.0
                    ? 'Default'
                    : 'Scale: ${(fontScale * 100).round()}%',
              ),
              Slider(
                value: fontScale,
                min: 0.9,
                max: 1.2,
                divisions: 6,
                label: '${(fontScale * 100).round()}%',
                onChanged: (value) async {
                  ref.read(fontScaleProvider.notifier).state = value;
                  await _persistAndSync(ref,
                    themeMode: themeMode,
                    accent: accent,
                    fontScale: value,
                  );
                },
              ),
            ],
          ),
        ),
        const Divider(),
        const ListTile(
          leading: Icon(Icons.notifications_outlined),
          title: Text('Daily quote notifications'),
          subtitle: Text(
            'Configure reminder time when notifications are implemented',
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('Account'),
          subtitle: const Text('Manage your profile and sign out'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ProfilePage(),
              ),
            );
          },
        ),
      ],
    );
  }
}

String _labelForAccent(AppAccentColor accent) {
  switch (accent) {
    case AppAccentColor.deepPurple:
      return 'Purple';
    case AppAccentColor.teal:
      return 'Teal';
    case AppAccentColor.amber:
      return 'Amber';
  }
}

Future<void> _persistAndSync(
  WidgetRef ref, {
  required ThemeMode themeMode,
  required AppAccentColor accent,
  required double fontScale,
}) async {
  await AppSettingsPersistence.save(
    themeMode: themeMode,
    accentColor: accent,
    fontScale: fontScale,
  );

  final user = ref.read(currentUserProvider);
  if (user == null) return;

  final authService = ref.read(authServiceProvider);
  await authService.updateProfile(
    extraData: AppSettingsPersistence.toMetadata(
      themeMode: themeMode,
      accentColor: accent,
      fontScale: fontScale,
    ),
  );
}
