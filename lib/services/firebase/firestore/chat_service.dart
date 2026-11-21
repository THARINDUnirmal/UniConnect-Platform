// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:uniconnect_platform/models/chat_model.dart';

// class ChatService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // 1. Add Message
//   Future<void> addMessage(ChatModel chat) async {
//     DocumentReference docRef = await _firestore
//         .collection('messages')
//         .add(chat.toJson());

//     await docRef.update({'id': docRef.id});
//   }

//   // 2. Delete Message
//   Future<void> deleteMessage(String messageId) async {
//     await _firestore.collection('messages').doc(messageId).delete();
//   }

//   // 3. Get All Messages Between Two Users
//   Stream<List<ChatModel>> getAllMessages(String senderId, String receiverId) {
//     return _firestore
//         .collection('messages')
//         .where('senderId', isEqualTo: senderId)
//         .snapshots()
//         .map((snapshot) {
//           return snapshot.docs
//               .map((doc) => ChatModel.fromJson(doc.data()))
//               .toList();
//         });
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  ChatService._();

  static final ChatService instance = ChatService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get currentUserId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  CollectionReference<Map<String, dynamic>> get _conversations =>
      _db.collection('conversations');

  // ---------------------------------------------------------
  // PRIVATE CHAT ID
  // ---------------------------------------------------------

  String createSingleChatId(String user1, String user2) {
    final ids = [user1, user2]..sort();
    return ids.join('_');
  }

  // ---------------------------------------------------------
  // CREATE SINGLE CHAT
  // ---------------------------------------------------------

  Future<String> createSingleChat(String friendId) async {
    final uid = currentUserId;

    if (uid == friendId) {
      throw Exception('You cannot chat with yourself');
    }

    final chatId = createSingleChatId(uid, friendId);

    final chatData = {
      'chatId': chatId,
      'type': 'single',
      'members': [uid, friendId],
      'lastMessage': '',
      'lastMessageSenderId': '',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    };

    final batch = _db.batch();

    batch.set(
      _chats.doc(uid).collection('single_chats').doc(chatId),
      chatData,
      SetOptions(merge: true),
    );

    batch.set(
      _chats.doc(friendId).collection('single_chats').doc(chatId),
      chatData,
      SetOptions(merge: true),
    );

    batch.set(_conversations.doc(chatId), {
      'chatId': chatId,
      'type': 'single',
      'members': [uid, friendId],
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await batch.commit();

    return chatId;
  }

  // ---------------------------------------------------------
  // CREATE GROUP CHAT
  // ---------------------------------------------------------

  Future<String> createGroupChat({
    required String groupName,
    required List<String> memberIds,
  }) async {
    final uid = currentUserId;

    final members = {
      uid,
      ...memberIds.where((id) => id.trim().isNotEmpty),
    }.toList();

    if (members.length < 2) {
      throw Exception('A group needs at least two members');
    }

    final groupRef = _conversations.doc();
    final groupId = groupRef.id;

    final groupData = {
      'chatId': groupId,
      'type': 'group',
      'groupName': groupName.trim(),
      'members': members,
      'createdBy': uid,
      'lastMessage': '',
      'lastMessageSenderId': '',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    };

    final batch = _db.batch();

    batch.set(groupRef, groupData);

    for (final memberId in members) {
      batch.set(
        _chats.doc(memberId).collection('group_chats').doc(groupId),
        groupData,
      );
    }

    await batch.commit();

    return groupId;
  }

  // ---------------------------------------------------------
  // GET SINGLE CHAT INBOX
  // ---------------------------------------------------------

  Stream<QuerySnapshot<Map<String, dynamic>>> getSingleChats() {
    return _chats
        .doc(currentUserId)
        .collection('single_chats')
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // ---------------------------------------------------------
  // GET GROUP CHAT INBOX
  // ---------------------------------------------------------

  Stream<QuerySnapshot<Map<String, dynamic>>> getGroupChats() {
    return _chats
        .doc(currentUserId)
        .collection('group_chats')
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // ---------------------------------------------------------
  // GET CHAT MESSAGES
  // ---------------------------------------------------------

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatId) {
    return _conversations
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // ---------------------------------------------------------
  // SEND MESSAGE
  // ---------------------------------------------------------

  Future<void> sendMessage({
    required String chatId,
    required String text,
    required List<String> members,
    required bool isGroup,
  }) async {
    final uid = currentUserId;
    final trimmedText = text.trim();

    if (trimmedText.isEmpty) return;

    final conversationRef = _conversations.doc(chatId);
    final messageRef = conversationRef.collection('messages').doc();

    final message = {
      'messageId': messageRef.id,
      'senderId': uid,
      'text': trimmedText,
      'type': 'text',
      'createdAt': FieldValue.serverTimestamp(),
    };

    final batch = _db.batch();

    batch.set(messageRef, message);

    batch.set(conversationRef, {
      'lastMessage': trimmedText,
      'lastMessageSenderId': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    for (final memberId in members) {
      final inboxRef = _chats
          .doc(memberId)
          .collection(isGroup ? 'group_chats' : 'single_chats')
          .doc(chatId);

      batch.set(inboxRef, {
        'chatId': chatId,
        "lastMessage": trimmedText,
        "lastMessageSenderId": uid,
        "updatedAt": FieldValue.serverTimestamp(),
        if (memberId != uid) "unreadCount": FieldValue.increment(1),
        if (memberId == uid) "unreadCount": 0,
      }, SetOptions(merge: true));
    }

    await batch.commit();
  }

  // ---------------------------------------------------------
  // RESET UNREAD COUNT
  // ---------------------------------------------------------

  Future<void> markChatRead({
    required String chatId,
    required bool isGroup,
  }) async {
    await _chats
        .doc(currentUserId)
        .collection(isGroup ? 'group_chats' : 'single_chats')
        .doc(chatId)
        .set({'unreadCount': 0}, SetOptions(merge: true));
  }

  // ---------------------------------------------------------
  // DELETE CHAT FROM MY INBOX
  // ---------------------------------------------------------

  Future<void> deleteChat({
    required String chatId,
    required bool isGroup,
  }) async {
    await _chats
        .doc(currentUserId)
        .collection(isGroup ? 'group_chats' : 'single_chats')
        .doc(chatId)
        .delete();
  }

  // ---------------------------------------------------------
  // DELETE A MESSAGE
  // ---------------------------------------------------------

  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  }) async {
    await _conversations
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  // ---------------------------------------------------------
  // GET CONVERSATION DETAILS
  // ---------------------------------------------------------

  Future<Map<String, dynamic>?> getConversation(String chatId) async {
    final snapshot = await _conversations.doc(chatId).get();
    return snapshot.data();
  }
}
