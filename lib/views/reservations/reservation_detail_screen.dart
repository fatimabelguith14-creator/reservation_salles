import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/reservation.dart';
import '../../utils/date_utils.dart';
import '../../view_models/reservation_view_model.dart';
import 'reservation_form_screen.dart';

/// Détail d'une réservation avec les actions Modifier / Supprimer.
class ReservationDetailScreen extends StatelessWidget {
  final Reservation reservation;

  const ReservationDetailScreen({super.key, required this.reservation});

  Future<void> _delete(BuildContext context) async {
    // 1) Demander confirmation
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la réservation ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    // 2) Supprimer (DELETE)
    final vm = context.read<ReservationViewModel>();
    final ok = await vm.deleteReservation(reservation.id!);
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Réservation supprimée.'), backgroundColor: Colors.green),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Erreur'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final isLoading = context.watch<ReservationViewModel>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la réservation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(r.venueName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _Row(icon: Icons.event, label: 'Événement', value: r.eventType),
          _Row(icon: Icons.calendar_month, label: 'Date', value: formatDateLong(r.date)),
          _Row(icon: Icons.schedule, label: 'Créneau', value: r.slot),
          _Row(icon: Icons.people, label: 'Invités', value: '${r.guests}'),
          _Row(icon: Icons.phone, label: 'Téléphone', value: r.phone),
          if (r.note.isNotEmpty)
            _Row(icon: Icons.notes, label: 'Remarque', value: r.note),
          const SizedBox(height: 32),

          // UPDATE : on remplace cet écran par le formulaire pré-rempli
          FilledButton.icon(
            onPressed: isLoading
                ? null
                : () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReservationFormScreen(reservation: r),
                      ),
                    ),
            icon: const Icon(Icons.edit),
            label: const Text('Modifier'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
          const SizedBox(height: 12),

          // DELETE
          OutlinedButton.icon(
            onPressed: isLoading ? null : () => _delete(context),
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Row({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, color: Colors.black87)),
    );
  }
}