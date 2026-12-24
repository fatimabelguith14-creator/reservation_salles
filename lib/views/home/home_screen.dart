import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../venues/venue_list_screen.dart';

/// Écran principal avec barre de navigation en bas.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<Widget> _pages = const [
    VenueListScreen(),
    _PlaceholderPage(title: 'Mes réservations', icon: Icons.event_note),
    _ProfilePlaceholder(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.celebration), label: 'Salles'),
          NavigationDestination(icon: Icon(Icons.event_note), label: 'Réservations'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

/// Page provisoire (remplacée plus tard par la liste des réservations).
class _PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PlaceholderPage({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Icon(icon, size: 80, color: Colors.grey)),
    );
  }
}

/// Profil provisoire (remplacé plus tard par l'écran Profil + Cloudinary).
class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder();

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();
    final user = authVm.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user?.displayName ?? '', style: const TextStyle(fontSize: 20)),
            Text(user?.email ?? ''),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => authVm.signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}