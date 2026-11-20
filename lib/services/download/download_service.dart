import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uniconnect_platform/utils/messages/pop_up_messages.dart';

class DownloadService {
  static Future<void> downloadImage(
    BuildContext context,
    String imageUrl,
  ) async {
    try {
      final dio = Dio();

      final directory = await getApplicationDocumentsDirectory();

      final fileName = imageUrl.split('/').last.split('?').first;

      final savePath = '${directory.path}/$fileName';

      await dio.download(
        imageUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            print('${(received / total * 100).toStringAsFixed(0)}%');
          }
        },
      );

      print('Image downloaded: $savePath');
      PopUpMessages().showSuccessSnackBar(context, "Image downloaded");
    } catch (e) {
      print('Download failed: $e');
      PopUpMessages().showErrorSnackBar(context, "Download failed");
    }
  }
}
