import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:uniconnect_platform/models/user_model.dart';

class ChatFirebaseServices {
  ChatFirebaseServices._();

  static final ChatFirebaseServices instance = ChatFirebaseServices._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  String get currentUserId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Please login first.');
    return user.uid;
  }

  // Deterministic ID: both users always open the same conversation.
  String chatIdFor(String first, String second) {
    final ids = [first, second]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // FOLLOWING USERS ONLY
  Stream<List<UserModel>> followingUsersStream() {
    return _users.doc(currentUserId).snapshots().asyncMap((snapshot) async {
      if (!snapshot.exists) return <UserModel>[];

      final following = List<String>.from(snapshot.data()?['following'] ?? [])
          .where((id) => id.isNotEmpty && id != currentUserId)
          .toList();

      if (following.isEmpty) return <UserModel>[];

      final users = <UserModel>[];

      // Firestore whereIn supports up to 30 values per query.
      for (var i = 0; i < following.length; i += 30) {
        final ids = following.skip(i).take(30).toList();

        final result = await _users
            .where(FieldPath.documentId, whereIn: ids)
            .get();

        users.addAll(
          result.docs.map(
            (doc) => UserModel.fromJson({...doc.data(), 'userId': doc.id}),
          ),
        );
      }

      // Preserve the following list order.
      final byId = {for (final user in users) user.userId: user};

      return following
          .where((id) => byId.containsKey(id))
          .map((id) => byId[id]!)
          .toList();
    });
  }

  // CHECK BLOCK STATUS IN BOTH DIRECTIONS
  Future<bool> isBlocked(String otherUserId) async {
    final me = currentUserId;

    final myBlock = await _users
        .doc(me)
        .collection('blockedUsers')
        .doc(otherUserId)
        .get();

    final theirBlock = await _users
        .doc(otherUserId)
        .collection('blockedUsers')
        .doc(me)
        .get();

    return myBlock.exists || theirBlock.exists;
  }

  // REAL-TIME BLOCK STATUS IN BOTH DIRECTIONS
  Stream<bool> blockedStatusStream(String otherUserId) {
    late StreamController<bool> controller;

    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? first;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? second;

    controller = StreamController<bool>(
      onListen: () {
        final myBlock = _users
            .doc(currentUserId)
            .collection('blockedUsers')
            .doc(otherUserId);

        final theirBlock = _users
            .doc(otherUserId)
            .collection('blockedUsers')
            .doc(currentUserId);

        bool mine = false;
        bool theirs = false;

        void emit() {
          if (!controller.isClosed) {
            controller.add(mine || theirs);
          }
        }

        first = myBlock.snapshots().listen((snapshot) {
          mine = snapshot.exists;
          emit();
        }, onError: controller.addError);

        second = theirBlock.snapshots().listen((snapshot) {
          theirs = snapshot.exists;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await first?.cancel();
        await second?.cancel();
      },
    );

    return controller.stream;
  }

  // BLOCK USER
  Future<void> blockUser(String otherUserId) async {
    if (otherUserId == currentUserId) {
      throw Exception('You cannot block yourself.');
    }

    await _users
        .doc(currentUserId)
        .collection('blockedUsers')
        .doc(otherUserId)
        .set({
          'userId': otherUserId,
          'blockedAt': FieldValue.serverTimestamp(),
        });
  }

  // UNBLOCK USER
  Future<void> unblockUser(String otherUserId) async {
    await _users
        .doc(currentUserId)
        .collection('blockedUsers')
        .doc(otherUserId)
        .delete();
  }

  // CREATE OR GET PRIVATE CHAT
  Future<String> createOrGetChat(UserModel friend) async {
    final me = currentUserId;

    if (me == friend.userId) {
      throw Exception('You cannot chat with yourself.');
    }

    final currentUserDoc = await _users.doc(me).get();

    if (!currentUserDoc.exists) {
      throw Exception('Your account was not found.');
    }

    // Following validation happens ONLY when creating/opening the chat.
    final following = List<String>.from(
      currentUserDoc.data()?['following'] ?? [],
    );

    if (!following.contains(friend.userId)) {
      throw Exception('You can only chat with users you follow.');
    }

    // Check blocks in both directions.
    if (await isBlocked(friend.userId)) {
      throw Exception('This conversation is unavailable.');
    }

    final id = chatIdFor(me, friend.userId);
    final chatRef = _chats.doc(id);

    final myData = currentUserDoc.data() ?? {};
    final myName = (myData['name'] ?? 'User').toString();
    final myPhoto = (myData['photoUrl'] ?? '').toString();

    await _db.runTransaction((transaction) async {
      final existing = await transaction.get(chatRef);

      if (!existing.exists) {
        transaction.set(chatRef, {
          'chatId': id,
          'members': [me, friend.userId],
          'memberNames': {me: myName, friend.userId: friend.name},
          'memberPhotos': {me: myPhoto, friend.userId: friend.photoUrl},
          'lastMessage': '',
          'lastSenderId': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'unreadCounts': {me: 0, friend.userId: 0},
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        final members = List<String>.from(existing.data()?['members'] ?? []);

        if (!members.contains(me) || !members.contains(friend.userId)) {
          throw Exception('Invalid conversation.');
        }
      }
    });

    return id;
  }

  // CHAT DOCUMENT STREAM
  Stream<DocumentSnapshot<Map<String, dynamic>>> chatStream(String chatId) {
    return _chats.doc(chatId).snapshots();
  }

  // MESSAGES STREAM
  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // SEND MESSAGE
  Future<void> sendMessage({
    required String chatId,
    required String receiverId,
    required String text,
  }) async {
    final message = text.trim();

    if (message.isEmpty) return;

    final me = currentUserId;
    final chatRef = _chats.doc(chatId);

    // Block check works in both directions.
    if (await isBlocked(receiverId)) {
      throw Exception('You cannot message this user.');
    }

    // IMPORTANT:
    // Do not check following status here.
    // The receiver must be able to reply even if they don't follow the sender.

    await _db.runTransaction((transaction) async {
      final chatSnapshot = await transaction.get(chatRef);

      if (!chatSnapshot.exists) {
        throw Exception('Conversation not found.');
      }

      final members = List<String>.from(chatSnapshot.data()?['members'] ?? []);

      if (!members.contains(me) || !members.contains(receiverId)) {
        throw Exception('You are not a member of this conversation.');
      }

      final messageRef = chatRef.collection('messages').doc();

      transaction.set(messageRef, {
        'senderId': me,
        'text': message,
        'timestamp': FieldValue.serverTimestamp(),
        'isDeleted': false,
      });

      transaction.update(chatRef, {
        'lastMessage': message,
        'lastSenderId': me,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCounts.$receiverId': FieldValue.increment(1),
      });
    });
  }

  // MARK AS READ
  Future<void> markAsRead(String chatId) async {
    await _chats.doc(chatId).update({'unreadCounts.$currentUserId': 0});
  }

  // DELETE MESSAGE FOR EVERYONE (sender only)
  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  }) async {
    final ref = _chats.doc(chatId).collection('messages').doc(messageId);

    final doc = await ref.get();

    if (!doc.exists) return;

    if (doc.data()?['senderId'] != currentUserId) {
      throw Exception('You can only delete your own messages.');
    }

    await ref.update({'text': 'This message was deleted', 'isDeleted': true});
  }

  // DELETE CHAT FOR CURRENT USER
  // Hides the conversation only for the current user.
  Future<void> deleteChatForMe(String chatId) async {
    await _users.doc(currentUserId).collection('hiddenChats').doc(chatId).set({
      'hidden': true,
      'hiddenAt': FieldValue.serverTimestamp(),
    });
  }

  // CHECK IF CHAT IS HIDDEN
  Future<bool> isChatHidden(String chatId) async {
    final doc = await _users
        .doc(currentUserId)
        .collection('hiddenChats')
        .doc(chatId)
        .get();

    return doc.exists;
  }

  // UNHIDE CHAT
  Future<void> unhideChat(String chatId) async {
    await _users
        .doc(currentUserId)
        .collection('hiddenChats')
        .doc(chatId)
        .delete();
  }

  // ALL CHATS BELONGING TO CURRENT USER (REAL-TIME)
  Stream<QuerySnapshot<Map<String, dynamic>>> allChatsStream() {
    return _chats.where('members', arrayContains: currentUserId).snapshots();
  }

  // GET USER BY ID
  Future<UserModel?> getUserById(String userId) async {
    final doc = await _users.doc(userId).get();

    if (!doc.exists || doc.data() == null) return null;

    return UserModel.fromJson({...doc.data()!, 'userId': doc.id});
  }
}
