import '../models/venue.dart';

/// Interface : accès au catalogue des salles (lecture seule).
abstract class VenueRepository {
  Stream<List<Venue>> watchVenues();
}