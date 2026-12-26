import 'dart:typed_data';

import '../repositories/auth_repository.dart';
import '../services/image_storage_service.dart';
import 'base_view_model.dart';

/// ViewModel du profil : modification du nom et de la photo.
class ProfileViewModel extends BaseViewModel {
  final AuthRepository _authRepository;
  final ImageStorageService _storage;

  ProfileViewModel(this._authRepository, this._storage);

  Future<bool> updateName(String name) =>
      runAction(() => _authRepository.updateProfile(displayName: name));

  /// 1) envoie la photo sur Cloudinary  2) enregistre l'URL dans le profil
  Future<bool> updatePhoto(Uint8List bytes, String fileName) =>
      runAction(() async {
        final url = await _storage.uploadImage(bytes, fileName);
        await _authRepository.updateProfile(photoUrl: url);
      });
}