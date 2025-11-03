import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker_lite/core/di/providers.dart' as core_providers;
import 'package:habit_tracker_lite/core/validation/validators.dart' as v;

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _pinController = TextEditingController();
  bool _rememberMe = true;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = ref.read(core_providers.authServiceProvider);
      final signedIn = await auth.isSignedIn();
      if (signedIn && mounted) {
        context.go('/');
      } else if (mounted) {
        setState(() => _checking = false);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 4),
            Text(
              'Sign in to continue to Habit Wallet Lite',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'PIN'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: _rememberMe,
                  onChanged: (v) => setState(() => _rememberMe = v ?? false),
                ),
                const Text('Remember me'),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final email = _emailController.text.trim();
                final pin = _pinController.text.trim();
                if (!v.isValidEmail(email)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid email address')),
                  );
                  return;
                }
                if (!v.isValidPin(pin)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN must be 4-6 digits')),
                  );
                  return;
                }
                final auth = ref.read(core_providers.authServiceProvider);
                await auth.signIn(email: email, pin: pin, rememberMe: _rememberMe);
                if (!context.mounted) return;
                context.go('/');
              },
              child: const Text('Sign in'),
            ),
          ],
        ),
      ),
    );
  }
}
