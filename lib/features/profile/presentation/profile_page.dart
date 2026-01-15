import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:quotevault/features/auth/application/auth_providers.dart';

/// Profile screen showing the current user's info and allowing basic updates.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _avatarController;
  bool _isSaving = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    final metadata = user?.userMetadata ?? <String, dynamic>{};

    _nameController = TextEditingController(
      text: (metadata['display_name'] ?? '') as String,
    );
    _avatarController = TextEditingController(
      text: (metadata['avatar_url'] ?? '') as String,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final authService = ref.read(authServiceProvider);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isSaving = true);
    try {
      final name = _nameController.text.trim();
      final avatar = _avatarController.text.trim();

      await authService.updateProfile(
        displayName: name.isEmpty ? null : name,
        avatarUrl: avatar.isEmpty ? null : avatar,
      );

      messenger.showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } catch (e, st) {
      debugPrint('Supabase updateProfile error: $e');
      debugPrint(st.toString());
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final user = ref.read(currentUserProvider);
    final messenger = ScaffoldMessenger.of(context);

    if (user == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('You must be signed in to change avatar.')),
      );
      return;
    }

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (picked == null) return;

      setState(() => _isSaving = true);

      final bytes = await picked.readAsBytes();
      final name = picked.name;
      final dotIndex = name.lastIndexOf('.');
      final ext = dotIndex != -1 ? name.substring(dotIndex) : '.jpg';

      final authService = ref.read(authServiceProvider);
      final publicUrl = await authService.uploadAvatar(
        userId: user.id,
        fileBytes: bytes,
        fileExtension: ext,
      );

      setState(() {
        _avatarController.text = publicUrl;
      });

      await _saveProfile();
    } catch (e, st) {
      debugPrint('Supabase uploadAvatar error: $e');
      debugPrint(st.toString());
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to upload avatar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final authController = ref.read(authControllerProvider.notifier);

    final metadata = user?.userMetadata ?? <String, dynamic>{};
    final effectiveAvatarUrl = _avatarController.text.trim().isNotEmpty
        ? _avatarController.text.trim()
        : (metadata['avatar_url'] as String?) ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundImage: effectiveAvatarUrl.isNotEmpty
                        ? NetworkImage(effectiveAvatarUrl)
                        : null,
                    child: effectiveAvatarUrl.isEmpty
                        ? const Icon(Icons.person, size: 36)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Change avatar'),
                    onPressed: _isSaving ? null : _pickAndUploadAvatar,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Display name',
              ),
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 24),
            if (user != null) ...[
              Text(
                'Signed in as',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                user.email ?? 'No email',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
            ] else ...[
              const Text('No user is currently signed in.'),
              const SizedBox(height: 24),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_isSaving ? 'Saving...' : 'Save changes'),
                onPressed: _isSaving ? null : _saveProfile,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.of(context).pop(); // close drawer
                await authController.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
