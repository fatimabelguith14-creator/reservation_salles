import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/connectivity_view_model.dart';

/// Affiche une bannière rouge en haut de l'écran quand il n'y a pas d'internet.
class OfflineBanner extends StatelessWidget {
  final Widget child;

  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityViewModel>().isOnline;

    return Column(
      children: [
        // Bannière animée (apparaît / disparaît en douceur)
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          child: isOnline
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: Colors.red.shade700,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        children: const [
                          Icon(Icons.wifi_off, color: Colors.white, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pas de connexion internet. Les données affichées '
                              'peuvent ne pas être à jour.',
                              style: TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),

        // L'écran de l'application, en dessous
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: !isOnline, // évite un double espace en haut
            child: child,
          ),
        ),
      ],
    );
  }
}