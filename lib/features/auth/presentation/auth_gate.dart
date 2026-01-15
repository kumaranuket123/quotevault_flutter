import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quotevault/features/auth/application/auth_providers.dart';
import 'package:quotevault/features/home/presentation/home_shell.dart';

/// AuthGate shows either the authenticated home shell or a simple
/// email/password sign-in/sign-up screen, based on Supabase auth state.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(authSessionProvider);

    return sessionAsync.when(
      data: (session) {
        if (session != null) {
          return const HomeShell();
        }
        return const _EmailPasswordAuthPage();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) {
        debugPrint('authSessionProvider error: $error');
        debugPrint(stackTrace.toString());
        return Scaffold(
          body: Center(
            child: Text('Auth error: ${error.toString()}'),
          ),
        );
      },
    );
  }
}

class _EmailPasswordAuthPage extends ConsumerStatefulWidget {
  const _EmailPasswordAuthPage();

  @override
  ConsumerState<_EmailPasswordAuthPage> createState() =>
      _EmailPasswordAuthPageState();
}

class _EmailPasswordAuthPageState
    extends ConsumerState<_EmailPasswordAuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);

    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (err, st) {
          debugPrint('AuthController error: $err');
          debugPrint(st.toString());
          final messenger = ScaffoldMessenger.of(context);
          messenger.showSnackBar(
            SnackBar(content: Text('Auth error: ${err.toString()}')),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('QuoteVault Auth')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: authState.isLoading
                    ? null
                    : () async {
                        final email = _emailController.text.trim();
                        final password = _passwordController.text.trim();
                        if (_isLogin) {
                          await authController.signInWithEmail(email, password);
                        } else {
                          await authController.signUpWithEmail(email, password);
                        }
                      },
                child: authState.isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isLogin ? 'Sign in' : 'Sign up'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: authState.isLoading
                  ? null
                  : () {
                      setState(() {
                        _isLogin = !_isLogin;
                      });
                    },
              child: Text(
                _isLogin
                    ? "Don't have an account? Create one"
                    : 'Already have an account? Sign in',
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: authState.isLoading
                  ? null
                  : () async {
                      final email = _emailController.text.trim();
                      if (email.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Enter your email to reset password'),
                          ),
                        );
                        return;
                      }
                      await authController.sendPasswordReset(email);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password reset email sent (if account exists).'),
                          ),
                        );
                      }
                    },
              child: const Text('Forgot password?'),
            ),
          ],
        ),
      ),
    );
  }
}
