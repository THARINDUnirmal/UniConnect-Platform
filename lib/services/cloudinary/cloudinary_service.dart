import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'hkvkwwmz';
  static const String uploadPreset = 'social_media_upload';

  static const int maxFileSize = 5 * 1024 * 1024;

  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  // Compatibility method if another screen still passes XFile
  static Future<Map<String, dynamic>> uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();

    return uploadBytes(bytes: bytes, fileName: image.name);
  }

  // Recommended method: upload saved bytes, not a temporary file path
  static Future<Map<String, dynamic>> uploadBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final extension = fileName.split('.').last.toLowerCase();

      if (!allowedExtensions.contains(extension)) {
        throw Exception('Only JPG, PNG and WEBP images are allowed.');
      }

      if (bytes.isEmpty) {
        throw Exception('Image is empty.');
      }

      if (bytes.length > maxFileSize) {
        throw Exception('Image size must be less than 5 MB.');
      }

      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', uri);

      request.fields['upload_preset'] = uploadPreset;

      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      final dynamic decoded = jsonDecode(responseBody);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid Cloudinary response.');
      }

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        final imageUrl = decoded['secure_url'];
        final publicId = decoded['public_id'];

        if (imageUrl == null || publicId == null) {
          throw Exception('Cloudinary image URL or public ID is missing.');
        }

        return {'imageUrl': imageUrl, 'publicId': publicId};
      }

      throw Exception(
        decoded['error']?['message'] ?? 'Cloudinary upload failed.',
      );
    } catch (e) {
      // Preserve the actual error for debugging
      rethrow;
    }
  }
}
