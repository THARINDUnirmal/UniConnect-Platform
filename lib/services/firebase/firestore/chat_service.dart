import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/chat_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. Add Message
  Future<void> addMessage(ChatModel chat) async {
    DocumentReference docRef = await _firestore
        .collection('messages')
        .add(chat.toJson());

    await docRef.update({'id': docRef.id});
  }

  // 2. Delete Message
  Future<void> deleteMessage(String messageId) async {
    await _firestore.collection('messages').doc(messageId).delete();
  }

  // 3. Get All Messages Between Two Users
  Stream<List<ChatModel>> getAllMessages(String senderId, String receiverId) {
    return _firestore
        .collection('messages')
        .where('senderId', isEqualTo: senderId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatModel.fromJson(doc.data()))
              .toList();
        });
  }
}
