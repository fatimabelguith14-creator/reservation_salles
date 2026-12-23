/// Traduit les codes d'erreur Firebase Auth en messages clairs en français.
String authErrorMessage(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'Cet email est déjà utilisé par un autre compte.';
    case 'invalid-email':
      return "L'adresse email n'est pas valide.";
    case 'weak-password':
      return 'Mot de passe trop court (6 caractères minimum).';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email ou mot de passe incorrect.';
    case 'user-disabled':
      return 'Ce compte a été désactivé.';
    case 'too-many-requests':
      return 'Trop de tentatives. Réessayez dans quelques minutes.';
    case 'network-request-failed':
      return 'Pas de connexion internet. Vérifiez votre réseau.';
    case 'popup-closed-by-user':
    case 'canceled':
      return 'Connexion Google annulée.';
    default:
      return 'Une erreur est survenue ($code).';
  }
}