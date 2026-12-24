/// Fonctions de validation des formulaires.
/// Chaque fonction renvoie null si c'est valide, sinon le message d'erreur.
class Validators {
  static String? required(String? value, {String field = 'Ce champ'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field est obligatoire.';
    }
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le nom est obligatoire.';
    }
    if (value.trim().length < 3) {
      return 'Le nom doit contenir au moins 3 caractères.';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "L'email est obligatoire.";
    }
    final regex = RegExp(r'^[\w\.\-]+@[\w\-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) {
      return "Format d'email invalide (ex : nom@gmail.com).";
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire.';
    }
    if (value.length < 6) {
      return 'Mot de passe trop court (6 caractères minimum).';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Veuillez confirmer le mot de passe.';
    }
    if (value != password) {
      return 'Les mots de passe ne correspondent pas.';
    }
    return null;
  }
    /// Numéro tunisien : 8 chiffres.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le téléphone est obligatoire.';
    }
    if (!RegExp(r'^[0-9]{8}$').hasMatch(value.trim())) {
      return 'Numéro invalide (8 chiffres, ex : 22123456).';
    }
    return null;
  }

  /// Nombre d'invités : entier positif, sans dépasser la capacité.
  static String? guests(String? value, int? maxCapacity) {
    if (value == null || value.trim().isEmpty) {
      return "Le nombre d'invités est obligatoire.";
    }
    final n = int.tryParse(value.trim());
    if (n == null || n <= 0) {
      return 'Entrez un nombre valide.';
    }
    if (maxCapacity != null && maxCapacity > 0 && n > maxCapacity) {
      return 'Maximum $maxCapacity invités pour cette salle.';
    }
    return null;
  }
}