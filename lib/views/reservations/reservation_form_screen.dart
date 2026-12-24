import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/reservation.dart';
import '../../models/venue.dart';
import '../../utils/constants.dart';
import '../../utils/date_utils.dart';
import '../../utils/validators.dart';
import '../../view_models/reservation_view_model.dart';

/// Formulaire utilisé pour AJOUTER (venue fourni)
/// ou MODIFIER (reservation fournie) une réservation.
class ReservationFormScreen extends StatefulWidget {
  final Venue? venue;
  final Reservation? reservation;

  const ReservationFormScreen({super.key, this.venue, this.reservation})
      : assert(venue != null || reservation != null);

  bool get isEditing => reservation != null;

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guestsController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime? _date;
  String _slot = kSlots.last; // "Soirée" par défaut
  String _eventType = kEventTypes.first; // "Mariage" par défaut

  // Créneaux déjà réservés pour cette salle
  Set<String> _bookedSlots = {};
  bool _loadingSlots = true;
  String? _ownSlotKey; // en modification : notre propre créneau reste choisissable

  @override
  void initState() {
    super.initState();
    final r = widget.reservation;
    if (r != null) {
      _date = r.date;
      _slot = r.slot;
      _eventType = r.eventType;
      _guestsController.text = r.guests.toString();
      _phoneController.text = r.phone;
      _noteController.text = r.note;
      _ownSlotKey = Reservation.slotKey(r.date, r.slot);
    }
    _loadBookedSlots();
  }

  @override
  void dispose() {
    _guestsController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String get _venueId => widget.venue?.id ?? widget.reservation!.venueId;
  String get _venueName => widget.venue?.name ?? widget.reservation!.venueName;

  Future<void> _loadBookedSlots() async {
    setState(() => _loadingSlots = true);
    final slots =
        await context.read<ReservationViewModel>().getBookedSlots(_venueId);
    if (!mounted) return;
    setState(() {
      _bookedSlots = slots;
      _loadingSlots = false;
    });
  }

  /// true si cette date est déjà prise pour ce créneau (par quelqu'un d'autre).
  bool _isBooked(DateTime day, String slot) {
    final key = Reservation.slotKey(day, slot);
    return _bookedSlots.contains(key) && key != _ownSlotKey;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate =
        _date != null && _date!.isBefore(today) ? _date! : today;
    final lastDate = DateTime(now.year + 2, 12, 31);

    // La date initiale doit être sélectionnable : on cherche la première libre
    var initial = _date ?? today;
    if (initial.isBefore(firstDate)) initial = firstDate;
    while (_isBooked(initial, _slot) && initial.isBefore(lastDate)) {
      initial = initial.add(const Duration(days: 1));
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      // Les dates déjà réservées pour ce créneau sont grisées
      selectableDayPredicate: (day) => !_isBooked(day, _slot),
      helpText: 'Date ($_slot)',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _onSlotChanged(String slot) {
    setState(() => _slot = slot);
    // Si la date choisie est déjà prise pour le nouveau créneau, on la retire
    if (_date != null && _isBooked(_date!, slot)) {
      setState(() => _date = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Cette date est déjà réservée en $slot. Choisissez une autre date.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez choisir la date de l'événement."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final vm = context.read<ReservationViewModel>();
    final guests = int.parse(_guestsController.text.trim());
    bool ok;

    if (widget.isEditing) {
      // UPDATE
      final updated = widget.reservation!.copyWith(
        date: _date,
        slot: _slot,
        eventType: _eventType,
        guests: guests,
        phone: _phoneController.text.trim(),
        note: _noteController.text.trim(),
      );
      ok = await vm.updateReservation(updated);
    } else {
      // CREATE
      final newReservation = Reservation(
        venueId: widget.venue!.id,
        venueName: widget.venue!.name,
        date: _date!,
        slot: _slot,
        eventType: _eventType,
        guests: guests,
        phone: _phoneController.text.trim(),
        note: _noteController.text.trim(),
      );
      ok = await vm.addReservation(newReservation);
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.isEditing
              ? 'Réservation modifiée.'
              : 'Réservation enregistrée !'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Erreur'), backgroundColor: Colors.red),
      );
      // Quelqu'un a peut-être réservé entre-temps : on recharge les créneaux
      _loadBookedSlots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ReservationViewModel>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Modifier la réservation' : 'Nouvelle réservation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Salle (non modifiable)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.celebration),
                  title: Text(_venueName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: widget.venue != null
                      ? Text('Capacité : ${widget.venue!.capacity} invités')
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // 1) Créneau (choisi en premier)
              DropdownButtonFormField<String>(
                initialValue: _slot,
                decoration: const InputDecoration(
                  labelText: 'Créneau',
                  prefixIcon: Icon(Icons.schedule),
                ),
                items: kSlots
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: isLoading ? null : (v) => _onSlotChanged(v!),
              ),
              const SizedBox(height: 16),

              // 2) Date (les dates prises pour ce créneau sont grisées)
              InkWell(
                onTap: (isLoading || _loadingSlots) ? null : _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Date de l'événement",
                    prefixIcon: const Icon(Icons.calendar_month),
                    helperText:
                        'Les dates déjà réservées en $_slot sont grisées.',
                    suffixIcon: _loadingSlots
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                  child: Text(
                    _date == null ? 'Choisir une date' : formatDateLong(_date!),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Type d'événement
              DropdownButtonFormField<String>(
                initialValue: _eventType,
                decoration: const InputDecoration(
                  labelText: "Type d'événement",
                  prefixIcon: Icon(Icons.event),
                ),
                items: kEventTypes
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _eventType = v!),
              ),
              const SizedBox(height: 16),

              // Nombre d'invités
              TextFormField(
                controller: _guestsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Nombre d'invités",
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (v) => Validators.guests(v, widget.venue?.capacity),
              ),
              const SizedBox(height: 16),

              // Téléphone
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: Validators.phone,
              ),
              const SizedBox(height: 16),

              // Note (facultative)
              TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Remarque (facultatif)',
                  prefixIcon: Icon(Icons.notes),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: isLoading ? null : _save,
                icon: isLoading
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: Text(widget.isEditing
                    ? 'Enregistrer les modifications'
                    : 'Confirmer la réservation'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}