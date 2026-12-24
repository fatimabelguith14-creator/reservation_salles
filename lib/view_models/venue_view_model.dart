import '../models/venue.dart';
import '../repositories/venue_repository.dart';
import 'base_view_model.dart';

/// ViewModel du catalogue des salles.
class VenueViewModel extends BaseViewModel {
  final VenueRepository _repository;

  VenueViewModel(this._repository);

  Stream<List<Venue>> watchVenues() => _repository.watchVenues();
}