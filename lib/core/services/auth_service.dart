import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Service responsible for interacting with Supabase Auth.
///
/// This keeps Supabase-specific details out of widgets and controllers
/// and gives us a single place to evolve auth behavior.
class AuthService {
  AuthService(this._client);

  final SupabaseClient _client;

  SupabaseClient get client => _client;

  /// Stream of auth state changes mapped to the current [Session].
  Stream<Session?> authStateChanges() {
    return _client.auth.onAuthStateChange.map((event) => event.session);
  }

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _client.auth.resetPasswordForEmail(email);
  }

  Future<User?> updateProfile({
    String? email,
    String? password,
    String? displayName,
    String? avatarUrl,
    Map<String, dynamic>? extraData,
  }) async {
    final data = <String, dynamic>{
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (extraData != null) ...extraData,
    };

    final response = await _client.auth.updateUser(
      UserAttributes(
        email: email,
        password: password,
        data: data.isEmpty ? null : data,
      ),
    );
    return response.user;
  }

  /// Uploads an avatar image to Supabase Storage and returns its public URL.
  ///
  /// Expects a storage bucket named `avatars` to exist in your Supabase
  /// project, with public read access (or a public bucket).
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List fileBytes,
    required String fileExtension,
  }) async {
    final fileName = 'avatar_$userId$fileExtension';
    final filePath = 'avatars/$userId/$fileName';

    await _client.storage.from('avatars').uploadBinary(
          filePath,
          fileBytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/*',
          ),
        );

    final publicUrl = _client.storage.from('avatars').getPublicUrl(filePath);
    return publicUrl;
  }
}
