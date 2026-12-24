import 'package:flutter/material.dart';

import '../../models/venue.dart';
import '../../utils/image_utils.dart';

/// Détail d'une salle : carrousel de photos + informations.
class VenueDetailScreen extends StatefulWidget {
  final Venue venue;

  const VenueDetailScreen({super.key, required this.venue});

  @override
  State<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  int _currentPhoto = 0;

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;

    return Scaffold(
      appBar: AppBar(title: Text(venue.name)),
      body: ListView(
        children: [
          // ----- Carrousel de photos -----
          SizedBox(
            height: 250,
            child: venue.photos.isEmpty
                ? const ColoredBox(
                    color: Colors.black12,
                    child: Center(child: Icon(Icons.image_not_supported, size: 64)),
                  )
                : PageView.builder(
                    itemCount: venue.photos.length,
                    onPageChanged: (i) => setState(() => _currentPhoto = i),
                    itemBuilder: (context, index) => Image.network(
                      cloudinaryResize(venue.photos[index]),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : const Center(child: CircularProgressIndicator()),
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.broken_image, size: 64)),
                    ),
                  ),
          ),

          // ----- Points indicateurs (●○○) -----
          if (venue.photos.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(venue.photos.length, (i) {
                  final active = i == _currentPhoto;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

          // ----- Informations -----
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venue.name,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _InfoRow(icon: Icons.location_on, text: venue.district),
                _InfoRow(icon: Icons.people, text: "Jusqu'à ${venue.capacity} invités"),
                _InfoRow(
                    icon: Icons.payments,
                    text: '${venue.price.toStringAsFixed(0)} DT'),
                if (venue.phone.isNotEmpty)
                  _InfoRow(icon: Icons.phone, text: venue.phone),
                const SizedBox(height: 16),
                const Text(
                  'Description',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(venue.description),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    // Le formulaire de réservation sera ajouté à l'étape suivante
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Réservation : bientôt disponible')),
                    );
                  },
                  icon: const Icon(Icons.event_available),
                  label: const Text('Réserver cette salle'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ligne "icône + texte" réutilisable.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}