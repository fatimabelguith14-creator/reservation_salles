import 'package:connectivity_plus/connectivity_plus.dart';

/// Surveille l'état de la connexion réseau (Wi-Fi, données mobiles...).
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  /// Flux qui émet true (connecté) / false (hors connexion) à chaque changement.
  Stream<bool> get onStatusChange =>
      _connectivity.onConnectivityChanged.map(_isOnline);

  /// Vérifie la connexion maintenant.
  Future<bool> isOnline() async =>
      _isOnline(await _connectivity.checkConnectivity());
}