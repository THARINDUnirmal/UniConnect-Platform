import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'hkvkwwmz';
  static const String uploadPreset = 'social_media_upload';

  static const int maxFileSize = 5 * 1024 * 1024;

  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  static Future<Map<String, dynamic>> uploadImage(XFile image) async {
    final extension = image.name.split('.').last.toLowerCase();

    if (!allowedExtensions.contains(extension)) {
      throw Exception('Only JPG, PNG and WEBP images are allowed.');
    }

    final bytes = await image.readAsBytes();

    if (bytes.length > maxFileSize) {
      throw Exception('Image size must be less than 5 MB.');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri);

    request.fields['upload_preset'] = uploadPreset;

    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: image.name),
    );

    final response = await request.send();

    final responseBody = await response.stream.bytesToString();

    final data = jsonDecode(responseBody);

    if (response.statusCode == 200) {
      final imageUrl = data['secure_url'];

      if (imageUrl == null) {
        throw Exception('Image URL not found.');
      }

      return {'imageUrl': data['secure_url'], 'publicId': data['public_id']};
    } else {
      throw Exception(data['error']?['message'] ?? 'Cloudinary upload failed.');
    }
  }
}
