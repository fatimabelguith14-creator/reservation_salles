import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../home/home_screen.dart';

/// Écran affiché tant que l'email n'est pas vérifié.
/// Vérifie automatiquement toutes les 3 secondes.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final verified = await context.read<AuthViewModel>().checkEmailVerified();
    if (verified && mounted) {
      _timer?.cancel();
      setState(() => _isVerified = true);
    }
  }

  Future<void> _resend() async {
    final vm = context.read<AuthViewModel>();
    final ok = await vm.resendVerificationEmail();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Email renvoyé !' : (vm.errorMessage ?? 'Erreur')),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Une fois l'email vérifié : on affiche l'accueil
    if (_isVerified) return const HomeScreen();

    final vm = context.watch<AuthViewModel>();
    final email = vm.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text("Vérification de l'email")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.mark_email_unread, size: 80, color: Colors.indigo),
            const SizedBox(height: 24),
            Text(
              'Un email de vérification a été envoyé à :\n$email\n\n'
              'Cliquez sur le lien dans cet email (pensez aux spams). '
              'Cette page se mettra à jour automatiquement.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: vm.isLoading ? null : _resend,
              icon: const Icon(Icons.refresh),
              label: const Text("Renvoyer l'email"),
            ),
            TextButton(
              onPressed: () => vm.signOut(),
              child: const Text('Utiliser un autre compte'),
            ),
          ],
        ),
      ),
    );
  }
}