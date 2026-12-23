import '../models/app_user.dart';

/// Interface : ce que l'application sait faire en matière d'authentification.
abstract class AuthRepository {
  /// Flux qui émet l'utilisateur connecté (ou null) à chaque changement.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> sendEmailVerification();

  /// Recharge l'utilisateur et renvoie true si son email est vérifié.
  Future<bool> reloadAndCheckEmailVerified();

  Future<void> updateProfile({String? displayName, String? photoUrl});

  Future<void> signOut();
}