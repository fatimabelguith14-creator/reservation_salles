import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/connectivity_service.dart';

/// ViewModel qui expose l'état de la connexion à toute l'application.
class ConnectivityViewModel extends ChangeNotifier {
  final ConnectivityService _service;
  StreamSubscription<bool>? _subscription;
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  ConnectivityViewModel(this._service) {
    _service.isOnline().then(_update); // état au démarrage
    _subscription = _service.onStatusChange.listen(_update); // changements
  }

  void _update(bool online) {
    if (online != _isOnline) {
      _isOnline = online;
      notifyListeners(); // la bannière s'affiche / disparaît
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}