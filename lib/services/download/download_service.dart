import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:file_saver/file_saver.dart';
import 'package:uniconnect_platform/utils/messages/pop_up_messages.dart';

class DownloadService {
  static Future<void> downloadImage(
    BuildContext context,
    String imageUrl,
  ) async {
    try {
      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.data == null || response.data!.isEmpty) {
        throw Exception("Image download failed");
      }

      final Uint8List imageBytes = Uint8List.fromList(response.data!);

      // Get image extension from URL
      final uri = Uri.parse(imageUrl);
      String fileName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : 'uniconnect_image.jpg';

      String extension = fileName.contains('.')
          ? fileName.split('.').last.toLowerCase()
          : 'jpg';

      if (!['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(extension)) {
        extension = 'jpg';
      }

      // Remove extension from name
      fileName = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;

      // Save to public Downloads folder
      await FileSaver.instance.saveToDownloads(
        name: fileName,
        bytes: imageBytes,
        fileExtension: extension,
        mimeType: MimeType.custom,
        customMimeType: 'image/$extension',
        subfolder: 'UniConnect',
      );

      if (!context.mounted) return;

      PopUpMessages().showSuccessSnackBar(
        context,
        "Image downloaded successfully!",
      );
    } catch (e) {
      debugPrint('Download failed: $e');

      if (!context.mounted) return;

      PopUpMessages().showErrorSnackBar(context, "Download failed");
    }
  }
}
