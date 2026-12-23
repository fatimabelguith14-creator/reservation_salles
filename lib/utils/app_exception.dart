/// Erreur métier avec un message lisible par l'utilisateur.
class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}