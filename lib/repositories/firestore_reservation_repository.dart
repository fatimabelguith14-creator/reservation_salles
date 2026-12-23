import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/reservation.dart';
import '../utils/app_exception.dart';
import 'reservation_repository.dart';

/// Implémentation de ReservationRepository avec Cloud Firestore.
/// Chemin des données : users/{uid}/reservations/{id}
class FirestoreReservationRepository implements ReservationRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Collection des réservations de l'utilisateur connecté.
  CollectionReference<Map<String, dynamic>> get _collection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw AppException('Vous devez être connecté.');
    }
    return _db.collection('users').doc(uid).collection('reservations');
  }

  @override
  Stream<List<Reservation>> watchReservations() {
    return _collection
        .orderBy('date')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Reservation.fromMap(doc.id, doc.data()))
            .toList());
  }

  @override
  Future<void> addReservation(Reservation reservation) async {
    try {
      await _collection.add(reservation.toMap());
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  @override
  Future<void> updateReservation(Reservation reservation) async {
    if (reservation.id == null) {
      throw AppException('Réservation introuvable.');
    }
    try {
      await _collection.doc(reservation.id).update(reservation.toMap());
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  @override
  Future<void> deleteReservation(String id) async {
    try {
      await _collection.doc(id).delete();
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  /// Traduit les codes d'erreur Firestore en français.
  String _firestoreMessage(String code) {
    switch (code) {
      case 'permission-denied':
        return "Vous n'avez pas le droit d'accéder à ces données.";
      case 'unavailable':
        return 'Service indisponible. Vérifiez votre connexion internet.';
      case 'not-found':
        return "Cette réservation n'existe plus.";
      default:
        return 'Erreur base de données ($code).';
    }
  }
}