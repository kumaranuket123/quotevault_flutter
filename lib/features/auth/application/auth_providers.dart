import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:quotevault/core/services/auth_service.dart';
import 'package:quotevault/core/services/quote_service.dart';
import 'package:quotevault/core/services/supabase_quote_service.dart';
import 'package:quotevault/core/services/favorites_collections_service.dart';

/// Exposes the global [SupabaseClient] instance provided by supabase_flutter.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Provides the [AuthService] wrapper around Supabase Auth.
final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});

/// Provides the [QuoteService] backed by Supabase.
final quoteServiceProvider = Provider<QuoteService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseQuoteService(client);
});

final favoriteServiceProvider = Provider<FavoriteService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return FavoriteService(client);
});

final collectionsServiceProvider = Provider<CollectionsService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return CollectionsService(client);
});

/// Stream of the current auth session; emits on login/logout.
final authSessionProvider = StreamProvider<Session?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges().distinct();
});

/// Convenience provider for the current user.
final currentUserProvider = Provider<User?>((ref) {
  final sessionAsync = ref.watch(authSessionProvider);
  return sessionAsync.maybeWhen(
    data: (session) => session?.user,
    orElse: () => null,
  );
});

/// Controller to perform auth operations (sign in, sign up, sign out, reset password).
///
/// The state is [AsyncValue<void>] representing the status of the latest
/// operation (loading, success, or error).
class AuthController extends AsyncNotifier<void> {
  late final AuthService _authService;

  @override
  FutureOr<void> build() {
    _authService = ref.read(authServiceProvider);
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await _authService.signInWithEmail(email: email, password: password);
      } catch (e, st) {
        debugPrint('Supabase signInWithEmail error: $e');
        debugPrint(st.toString());
        rethrow;
      }
    });
  }

  Future<void> signUpWithEmail(
    String email,
    String password, {
    String? displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await _authService.signUpWithEmail(
          email: email,
          password: password,
          data: {
            if (displayName != null) 'display_name': displayName,
          },
        );
      } catch (e, st) {
        debugPrint('Supabase signUpWithEmail error: $e');
        debugPrint(st.toString());
        rethrow;
      }
    });
  }

  Future<void> sendPasswordReset(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await _authService.sendPasswordResetEmail(email);
      } catch (e, st) {
        debugPrint('Supabase sendPasswordReset error: $e');
        debugPrint(st.toString());
        rethrow;
      }
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await _authService.signOut();
      } catch (e, st) {
        debugPrint('Supabase signOut error: $e');
        debugPrint(st.toString());
        rethrow;
      }
    });
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
