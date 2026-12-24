import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../view_models/auth_view_model.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

/// Décide quel écran afficher selon l'état de connexion.
/// Firebase garde la session : au redémarrage, l'utilisateur reste connecté.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();

    return StreamBuilder<AppUser?>(
      stream: authVm.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) return const LoginScreen();          // pas connecté
        if (!user.emailVerified) return const VerifyEmailScreen(); // email pas vérifié
        return const HomeScreen();                              // tout est OK
      },
    );
  }
}