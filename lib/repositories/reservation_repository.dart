import '../models/reservation.dart';

/// Interface : opérations CRUD sur les réservations de l'utilisateur connecté.
abstract class ReservationRepository {
  /// Flux en temps réel de toutes les réservations de l'utilisateur.
  Stream<List<Reservation>> watchReservations();

  Future<void> addReservation(Reservation reservation);

  Future<void> updateReservation(Reservation reservation);

  Future<void> deleteReservation(String id);
}