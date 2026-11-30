import 'package:cloud_firestore/cloud_firestore.dart';

class AiConfigService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> getGeminiApiKey() async {
    try {
      final doc = await _firestore.collection('ai_config').doc('gemini').get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data();

      final apiKey = data?['apiKey'] as String?;

      if (apiKey == null || apiKey.trim().isEmpty) {
        return null;
      }

      return apiKey.trim();
    } catch (e) {
      print('Failed to fetch Gemini API key: $e');
      return null;
    }
  }
}
