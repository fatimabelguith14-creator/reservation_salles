import 'package:flutter/foundation.dart';

import '../services/connectivity_service.dart';
import '../utils/app_exception.dart';

/// Classe mère des ViewModels : gère le chargement, les erreurs
/// et vérifie la connexion avant chaque action réseau.
abstract class BaseViewModel extends ChangeNotifier {
  static final ConnectivityService _connectivity = ConnectivityService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Exécute une action en affichant le chargement.
  /// Renvoie true si tout s'est bien passé, false sinon (message dans errorMessage).
  Future<bool> runAction(Future<void> Function() action) async {
    // 1) Pas de réseau : on prévient tout de suite l'utilisateur
    if (!await _connectivity.isOnline()) {
      _errorMessage =
          'Pas de connexion internet. Vérifiez votre réseau puis réessayez.';
      notifyListeners();
      return false;
    }

    // 2) Exécution avec indicateur de chargement
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Erreur inattendue : $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}