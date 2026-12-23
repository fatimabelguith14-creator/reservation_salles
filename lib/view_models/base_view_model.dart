import 'package:flutter/foundation.dart';
import '../utils/app_exception.dart';

/// Classe mère des ViewModels : gère le chargement et les erreurs.
abstract class BaseViewModel extends ChangeNotifier {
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