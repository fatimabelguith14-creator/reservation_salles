import '../models/reservation.dart';
import '../repositories/reservation_repository.dart';
import 'base_view_model.dart';

/// ViewModel des réservations (CRUD).
class ReservationViewModel extends BaseViewModel {
  final ReservationRepository _repository;

  ReservationViewModel(this._repository);

  /// Flux en temps réel des réservations de l'utilisateur.
  Stream<List<Reservation>> watchReservations() =>
      _repository.watchReservations();

  /// Créneaux déjà réservés pour une salle (vide en cas d'erreur).
  Future<Set<String>> getBookedSlots(String venueId) async {
    try {
      return await _repository.getBookedSlots(venueId);
    } catch (_) {
      return {};
    }
  }

  Future<bool> addReservation(Reservation r) =>
      runAction(() => _repository.addReservation(r));

  Future<bool> updateReservation(Reservation r) =>
      runAction(() => _repository.updateReservation(r));

  Future<bool> deleteReservation(String id) =>
      runAction(() => _repository.deleteReservation(id));
}