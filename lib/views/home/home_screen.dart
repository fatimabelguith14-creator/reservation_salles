import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';

/// Écran d'accueil (provisoire) : sera remplacé par la liste des réservations.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();
    final user = authVm.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => authVm.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Text('Bonjour ${user?.displayName ?? user?.email ?? ''} !'),
      ),
    );
  }
}