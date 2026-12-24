import '../models/reservation.dart';

/// Interface : opérations CRUD sur les réservations de l'utilisateur connecté.
abstract class ReservationRepository {
  /// Flux en temps réel de toutes les réservations de l'utilisateur.
  Stream<List<Reservation>> watchReservations();

  /// Créneaux déjà réservés pour une salle (ex : {"2027-06-14_soir"}).
  Future<Set<String>> getBookedSlots(String venueId);

  Future<void> addReservation(Reservation reservation);

  Future<void> updateReservation(Reservation reservation);

  Future<void> deleteReservation(String id);
}