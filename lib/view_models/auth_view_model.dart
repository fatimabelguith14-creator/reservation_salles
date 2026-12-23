import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import 'base_view_model.dart';

/// ViewModel de l'authentification.
class AuthViewModel extends BaseViewModel {
  final AuthRepository _repository;

  AuthViewModel(this._repository);

  /// Flux de l'utilisateur connecté (utilisé pour la session).
  Stream<AppUser?> get authStateChanges => _repository.authStateChanges();

  AppUser? get currentUser => _repository.currentUser;

  Future<bool> signUp(String name, String email, String password) =>
      runAction(() => _repository.signUp(
          name: name, email: email, password: password));

  Future<bool> signIn(String email, String password) =>
      runAction(() => _repository.signIn(email: email, password: password));

  Future<bool> signInWithGoogle() =>
      runAction(() => _repository.signInWithGoogle());

  Future<bool> sendPasswordResetEmail(String email) =>
      runAction(() => _repository.sendPasswordResetEmail(email));

  Future<bool> resendVerificationEmail() =>
      runAction(() => _repository.sendEmailVerification());

  Future<bool> checkEmailVerified() =>
      _repository.reloadAndCheckEmailVerified();

  Future<bool> updateProfile({String? displayName, String? photoUrl}) =>
      runAction(() => _repository.updateProfile(
          displayName: displayName, photoUrl: photoUrl));

  Future<void> signOut() => _repository.signOut();
}