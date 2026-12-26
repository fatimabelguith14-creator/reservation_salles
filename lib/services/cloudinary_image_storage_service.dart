import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../utils/app_exception.dart';
import '../utils/cloudinary_config.dart';
import 'image_storage_service.dart';

/// Envoi des images sur Cloudinary (upload preset non signé).
class CloudinaryImageStorageService implements ImageStorageService {
  @override
  Future<String> uploadImage(Uint8List bytes, String fileName) async {
    final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$kCloudinaryCloudName/image/upload');

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = kCloudinaryUploadPreset
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

    try {
      final response = await request.send().timeout(const Duration(seconds: 30));
      final body = await response.stream.bytesToString();

      if (response.statusCode != 200) {
        throw AppException(
            "Échec de l'envoi de la photo (code ${response.statusCode}).");
      }
      final data = jsonDecode(body) as Map<String, dynamic>;
      return data['secure_url'] as String;
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw AppException("L'envoi de la photo a pris trop de temps. Réessayez.");
    } catch (_) {
      throw AppException(
          "Impossible d'envoyer la photo. Vérifiez votre connexion internet.");
    }
  }
}