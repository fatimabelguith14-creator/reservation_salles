import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/reservation.dart';
import '../../utils/date_utils.dart';
import '../../view_models/reservation_view_model.dart';
import 'reservation_detail_screen.dart';

/// Liste des réservations de l'utilisateur (temps réel).
class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  late final Stream<List<Reservation>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReservationViewModel>().watchReservations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: StreamBuilder<List<Reservation>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Erreur de chargement :\n${snapshot.error}',
                    textAlign: TextAlign.center),
              ),
            );
          }
          final reservations = snapshot.data ?? [];
          if (reservations.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.event_busy, size: 80, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      "Aucune réservation.\nChoisissez une salle dans l'onglet « Salles ».",
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final today = DateTime.now();
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final r = reservations[index];
              final isPast = r.date.isBefore(
                  DateTime(today.year, today.month, today.day));
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isPast ? Colors.grey : null,
                    child: const Icon(Icons.celebration),
                  ),
                  title: Text(r.venueName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${r.eventType} • ${formatDateShort(r.date)} • ${r.slot}'),
                  trailing: isPast
                      ? const Chip(label: Text('Passée'))
                      : const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReservationDetailScreen(reservation: r),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}