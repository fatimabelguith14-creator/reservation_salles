import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/reservation.dart';
import '../utils/app_exception.dart';
import 'reservation_repository.dart';

/// Implémentation avec Cloud Firestore.
/// - Réservations privées : users/{uid}/reservations/{id}
/// - Créneaux occupés (publics) : venues/{venueId}/bookedSlots/{date_creneau}
class FirestoreReservationRepository implements ReservationRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const _alreadyBooked =
      'Cette salle est déjà réservée à cette date pour ce créneau.';

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw AppException('Vous devez être connecté.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('users').doc(_uid).collection('reservations');

  DocumentReference<Map<String, dynamic>> _slotRef(String venueId, String key) =>
      _db.collection('venues').doc(venueId).collection('bookedSlots').doc(key);

  Map<String, dynamic> _slotData(Reservation r, String reservationId) => {
        'userId': _uid,
        'reservationId': reservationId,
        'date': Timestamp.fromDate(r.date),
        'slot': r.slot,
      };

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
  Future<Set<String>> getBookedSlots(String venueId) async {
    try {
      final snap = await _db
          .collection('venues')
          .doc(venueId)
          .collection('bookedSlots')
          .get();
      return snap.docs.map((d) => d.id).toSet();
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  @override
  Future<void> addReservation(Reservation r) async {
    try {
      final resRef = _collection.doc(); // nouvel id généré
      final slotRef = _slotRef(r.venueId, Reservation.slotKey(r.date, r.slot));

      // Transaction : le créneau et la réservation sont créés ensemble
      final ok = await _db.runTransaction<bool>((tx) async {
        final slotSnap = await tx.get(slotRef);
        if (slotSnap.exists) return false; // déjà pris
        tx.set(slotRef, _slotData(r, resRef.id));
        tx.set(resRef, r.toMap());
        return true;
      });
      if (!ok) throw AppException(_alreadyBooked);
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  @override
  Future<void> updateReservation(Reservation r) async {
    if (r.id == null) throw AppException('Réservation introuvable.');
    try {
      final resRef = _collection.doc(r.id);

      final ok = await _db.runTransaction<bool>((tx) async {
        // Lire l'ancienne version pour connaître l'ancien créneau
        final oldSnap = await tx.get(resRef);
        if (!oldSnap.exists) throw AppException('Réservation introuvable.');
        final old = Reservation.fromMap(oldSnap.id, oldSnap.data()!);

        final oldKey = Reservation.slotKey(old.date, old.slot);
        final newKey = Reservation.slotKey(r.date, r.slot);

        if (oldKey != newKey) {
          final newSlotRef = _slotRef(r.venueId, newKey);
          final newSlotSnap = await tx.get(newSlotRef);
          if (newSlotSnap.exists) return false; // nouveau créneau déjà pris
          tx.delete(_slotRef(old.venueId, oldKey)); // libérer l'ancien
          tx.set(newSlotRef, _slotData(r, r.id!)); // réserver le nouveau
        }
        tx.update(resRef, r.toMap());
        return true;
      });
      if (!ok) throw AppException(_alreadyBooked);
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  @override
  Future<void> deleteReservation(String id) async {
    try {
      final resRef = _collection.doc(id);
      await _db.runTransaction<void>((tx) async {
        final snap = await tx.get(resRef);
        if (!snap.exists) return;
        final r = Reservation.fromMap(snap.id, snap.data()!);
        // Libérer le créneau + supprimer la réservation
        tx.delete(_slotRef(r.venueId, Reservation.slotKey(r.date, r.slot)));
        tx.delete(resRef);
      });
    } on FirebaseException catch (e) {
      throw AppException(_firestoreMessage(e.code));
    }
  }

  /// Traduit les codes d'erreur Firestore en français.
  String _firestoreMessage(String code) {
    switch (code) {
      case 'permission-denied':
        return _alreadyBooked;
      case 'unavailable':
        return 'Service indisponible. Vérifiez votre connexion internet.';
      case 'not-found':
        return "Cette réservation n'existe plus.";
      default:
        return 'Erreur base de données ($code).';
    }
  }
}