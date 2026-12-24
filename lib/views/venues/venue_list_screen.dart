import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/venue.dart';
import '../../utils/image_utils.dart';
import '../../view_models/venue_view_model.dart';
import 'venue_detail_screen.dart';

/// Catalogue des salles de fête (mise à jour en temps réel).
class VenueListScreen extends StatefulWidget {
  const VenueListScreen({super.key});

  @override
  State<VenueListScreen> createState() => _VenueListScreenState();
}

class _VenueListScreenState extends State<VenueListScreen> {
  late final Stream<List<Venue>> _venuesStream;

  @override
  void initState() {
    super.initState();
    // Le flux est créé une seule fois (et pas à chaque reconstruction)
    _venuesStream = context.read<VenueViewModel>().watchVenues();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Salles de fête à Sousse')),
      body: StreamBuilder<List<Venue>>(
        stream: _venuesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Impossible de charger les salles.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final venues = snapshot.data ?? [];
          if (venues.isEmpty) {
            return const Center(child: Text('Aucune salle disponible.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: venues.length,
            itemBuilder: (context, index) => _VenueCard(venue: venues[index]),
          );
        },
      ),
    );
  }
}

/// Carte d'une salle dans la liste.
class _VenueCard extends StatelessWidget {
  final Venue venue;

  const _VenueCard({required this.venue});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VenueDetailScreen(venue: venue)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo principale
            SizedBox(
              height: 180,
              width: double.infinity,
              child: venue.coverPhoto == null
                  ? const ColoredBox(
                      color: Colors.black12,
                      child: Icon(Icons.image_not_supported, size: 48),
                    )
                  : Image.network(
                      cloudinaryResize(venue.coverPhoto!, width: 600),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : const Center(child: CircularProgressIndicator()),
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.broken_image, size: 48)),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    venue.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(venue.district),
                  ]),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Icon(Icons.people, size: 16),
                        const SizedBox(width: 4),
                        Text('${venue.capacity} invités'),
                      ]),
                      Text(
                        '${venue.price.toStringAsFixed(0)} DT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}