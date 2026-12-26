import 'dart:typed_data';

/// Interface : stockage d'images en ligne.
abstract class ImageStorageService {
  /// Envoie l'image et renvoie son URL publique.
  Future<String> uploadImage(Uint8List bytes, String fileName);
}