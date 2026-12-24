import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/venue.dart';
import 'venue_repository.dart';

/// Catalogue des salles stocké dans la collection Firestore "venues".
class FirestoreVenueRepository implements VenueRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Stream<List<Venue>> watchVenues() {
    return _db
        .collection('venues')
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Venue.fromMap(doc.id, doc.data()))
            .toList());
  }
}