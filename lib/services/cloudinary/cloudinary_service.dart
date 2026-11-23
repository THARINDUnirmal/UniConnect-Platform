import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'hkvkwwmz';
  static const String uploadPreset = 'social_media_upload';

  static const int maxFileSize = 5 * 1024 * 1024;

  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  static Future<Map<String, dynamic>> uploadImage(XFile image) async {
    try {
      // Get extension from image file
      final extension = image.name.split('.').last.toLowerCase();

      if (!allowedExtensions.contains(extension)) {
        throw Exception('Only JPG, PNG and WEBP images are allowed.');
      }

      // Read image bytes
      final bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      // Check image size
      if (bytes.length > maxFileSize) {
        throw Exception('Image size must be less than 5 MB.');
      }

      // Cloudinary upload endpoint
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', uri);

      request.fields['upload_preset'] = uploadPreset;

      // Correct MultipartFile.fromBytes usage
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: image.name),
      );

      // Send request
      final streamedResponse = await request.send();

      final responseBody = await streamedResponse.stream.bytesToString();

      final data = jsonDecode(responseBody);

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        final imageUrl = data['secure_url'];
        final publicId = data['public_id'];

        if (imageUrl == null || publicId == null) {
          throw Exception('Cloudinary image URL or public ID is missing.');
        }

        return {'imageUrl': imageUrl, 'publicId': publicId};
      } else {
        final errorMessage =
            data['error']?['message'] ?? 'Cloudinary upload failed';

        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Cloudinary upload error: $e');
    }
  }
}
