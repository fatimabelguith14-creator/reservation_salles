import 'package:cloud_firestore/cloud_firestore.dart';

/// Modèle d'une réservation de salle de fête.
class Reservation {
  final String? id;
  final String venueId;
  final String venueName;
  final DateTime date;
  final String slot; // créneau : "Après-midi" ou "Soirée"
  final String eventType; // Mariage, Fiançailles, ...
  final int guests; // nombre d'invités
  final String phone;
  final String note;
  final DateTime? createdAt;

  Reservation({
    this.id,
    required this.venueId,
    required this.venueName,
    required this.date,
    required this.slot,
    required this.eventType,
    required this.guests,
    required this.phone,
    this.note = '',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'venueId': venueId,
      'venueName': venueName,
      'date': Timestamp.fromDate(date),
      'slot': slot,
      'eventType': eventType,
      'guests': guests,
      'phone': phone,
      'note': note,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  factory Reservation.fromMap(String id, Map<String, dynamic> map) {
    return Reservation(
      id: id,
      venueId: map['venueId'] ?? '',
      venueName: map['venueName'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      slot: map['slot'] ?? '',
      eventType: map['eventType'] ?? '',
      guests: (map['guests'] ?? 0).toInt(),
      phone: map['phone'] ?? '',
      note: map['note'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Reservation copyWith({
    String? id,
    String? venueId,
    String? venueName,
    DateTime? date,
    String? slot,
    String? eventType,
    int? guests,
    String? phone,
    String? note,
  }) {
    return Reservation(
      id: id ?? this.id,
      venueId: venueId ?? this.venueId,
      venueName: venueName ?? this.venueName,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      eventType: eventType ?? this.eventType,
      guests: guests ?? this.guests,
      phone: phone ?? this.phone,
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }
    /// Identifiant unique d'un créneau : "2027-06-14_soir" ou "2027-06-14_aprem".
  static String slotKey(DateTime date, String slot) {
    final d = '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final s = slot == 'Soirée' ? 'soir' : 'aprem';
    return '${d}_$s';
  }
}