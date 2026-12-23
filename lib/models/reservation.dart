import 'package:cloud_firestore/cloud_firestore.dart';

/// Modèle d'une réservation de salle.
class Reservation {
  final String? id; // null tant que la réservation n'est pas enregistrée
  final String room;
  final DateTime date;
  final String startTime; // format "HH:mm"
  final String endTime; // format "HH:mm"
  final String purpose;
  final DateTime? createdAt;

  Reservation({
    this.id,
    required this.room,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.purpose,
    this.createdAt,
  });

  /// Objet Dart -> Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'room': room,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
      'purpose': purpose,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  /// Document Firestore -> objet Dart
  factory Reservation.fromMap(String id, Map<String, dynamic> map) {
    return Reservation(
      id: id,
      room: map['room'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      purpose: map['purpose'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Copie avec certains champs modifiés (utile pour la modification)
  Reservation copyWith({
    String? id,
    String? room,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? purpose,
  }) {
    return Reservation(
      id: id ?? this.id,
      room: room ?? this.room,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      purpose: purpose ?? this.purpose,
      createdAt: createdAt,
    );
  }
}