import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/user_model.dart';

class UserFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'users';

  // save user
  Future<void> saveUser(UserModel user) async {
    await _firestore.collection(_collection).doc(user.userId).set({
      ...user.toJson(),
      'nameSearch': user.name.trim().toLowerCase(),
      'accountCreateDate': FieldValue.serverTimestamp(),
    });
  }

  // get user
  Future<UserModel?> getUser({required String userId}) async {
    final doc = await _firestore.collection(_collection).doc(userId).get();

    if (doc.exists && doc.data() != null) {
      return UserModel.fromJson({...doc.data()!, 'userId': doc.id});
    }

    return null;
  }

  // delete user
  Future<void> deleteUser(String userId) async {
    await _firestore.collection(_collection).doc(userId).delete();
  }

  // update user

  Future<void> updateUser(
    String userId,
    Map<String, dynamic> updatedData,
  ) async {
    final Map<String, dynamic> data = Map<String, dynamic>.from(updatedData);

    if (data.containsKey('name')) {
      final String updatedName = (data['name'] ?? '').toString();
      data['nameSearch'] = updatedName.trim().toLowerCase();
    }

    await _firestore.collection(_collection).doc(userId).update(data);
  }

  // PREFIX SEARCH USERS
  Future<List<UserModel>> searchUsers(String searchText) async {
    try {
      final String searchName = searchText.trim().toLowerCase();

      if (searchName.isEmpty) {
        return [];
      }

      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('nameSearch')
          .startAt([searchName])
          .endAt(['$searchName\uf8ff'])
          .limit(10)
          .get();

      final List<UserModel> results = snapshot.docs.map((doc) {
        return UserModel.fromJson({...doc.data(), 'userId': doc.id});
      }).toList();

      return results;
    } catch (e) {
      print('Error searching users: $e');
      rethrow;
    }
  }

  // MIGRATE EXISTING USERS
  // Future<void> migrateExistingUsersNameSearch() async {
  //   try {
  //     final snapshot = await _firestore.collection(_collection).get();

  //     for (int i = 0; i < snapshot.docs.length; i += 500) {
  //       final batch = _firestore.batch();

  //       final int end = (i + 500 < snapshot.docs.length)
  //           ? i + 500
  //           : snapshot.docs.length;

  //       for (int j = i; j < end; j++) {
  //         final doc = snapshot.docs[j];

  //         final String name = (doc.data()['name'] ?? '').toString();

  //         batch.update(doc.reference, {
  //           'nameSearch': name.trim().toLowerCase(),
  //         });
  //       }

  //       await batch.commit();
  //     }

  //     print('Existing users migration completed!');
  //   } catch (e) {
  //     print('Migration error: $e');
  //     rethrow;
  //   }
  // }

  // CHECK FRIEND STATUS REALTIME (legacy friend-list support)
  Stream<bool> isFriendStream(String currentUserId, String friendUserId) {
    return _firestore
        .collection(_collection)
        .doc(currentUserId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return false;

          final data = snapshot.data()!;
          final List<dynamic> friends = data['userFriends'] ?? [];

          return friends.any((friend) {
            return friend is Map && friend['userId'] == friendUserId;
          });
        });
  }

  // CHECK FOLLOW STATUS IN REALTIME
  Stream<bool> isFollowingStream(String currentUserId, String targetUserId) {
    return _firestore
        .collection(_collection)
        .doc(currentUserId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return false;
          final data = snapshot.data() ?? {};
          final List<dynamic> following = data['following'] ?? const [];
          return following.contains(targetUserId);
        });
  }

  // FOLLOW / UNFOLLOW USER TRANSACTIONALLY
  // Returns true when the current user is following after the operation.
  Future<bool> toggleFollow(String currentUserId, String targetUserId) async {
    if (currentUserId.trim().isEmpty || targetUserId.trim().isEmpty) {
      throw Exception('User IDs cannot be empty');
    }
    if (currentUserId == targetUserId) return false;

    final currentRef = _firestore.collection(_collection).doc(currentUserId);
    final targetRef = _firestore.collection(_collection).doc(targetUserId);

    return _firestore.runTransaction<bool>((transaction) async {
      // Firestore transactions require all reads before any writes.
      final currentSnap = await transaction.get(currentRef);
      final targetSnap = await transaction.get(targetRef);
      if (!currentSnap.exists || !targetSnap.exists) {
        throw Exception('User not found');
      }

      final currentData = currentSnap.data() ?? {};
      final targetData = targetSnap.data() ?? {};
      final List<dynamic> currentFollowing = List<dynamic>.from(
        currentData['following'] ?? const [],
      );
      final List<dynamic> targetFollowers = List<dynamic>.from(
        targetData['followers'] ?? const [],
      );
      final bool alreadyFollowing = currentFollowing.contains(targetUserId);

      if (alreadyFollowing) {
        transaction.update(currentRef, {
          'following': FieldValue.arrayRemove([targetUserId]),
          'followingCount': FieldValue.increment(-1),
        });
        transaction.update(targetRef, {
          'followers': FieldValue.arrayRemove([currentUserId]),
          'followersCount': FieldValue.increment(-1),
        });
        return false;
      }

      // Avoid count/list inconsistencies if older data has a count but no ID array.
      final bool followerAlreadyListed = targetFollowers.contains(
        currentUserId,
      );
      transaction.update(currentRef, {
        'following': FieldValue.arrayUnion([targetUserId]),
        'followingCount': FieldValue.increment(1),
      });
      transaction.update(targetRef, {
        'followers': FieldValue.arrayUnion([currentUserId]),
        if (!followerAlreadyListed) 'followersCount': FieldValue.increment(1),
      });
      return true;
    });
  }

  // Compatibility helper for older screens that call addFriend().
  // This now performs a follow operation instead of writing userFriends.
  Future<bool> addFriend(String currentUserId, String friendUserId) {
    return toggleFollow(currentUserId, friendUserId);
  }

  Future<int> getFriendCount({required String currentUserId}) async {
    try {
      UserModel? userData = await getUser(userId: currentUserId);

      int friendCount = userData!.userFriends.length.toInt();
      return friendCount;
    } catch (error) {
      print("error friend count get $error");
      return 0;
    }
  }

  // GET PEOPLE YOU MAY KNOW
  // Excludes the current user and people already followed.
  Future<List<UserModel>> getSuggestedUsers({
    required String currentUserId,
  }) async {
    try {
      // Get current user's following IDs
      final currentUser = await getUser(userId: currentUserId);

      if (currentUser == null) return [];

      final followingIds = currentUser.following;

      // Fetch users
      final snapshot = await _firestore.collection(_collection).limit(60).get();

      final List<UserModel> users = snapshot.docs.map((doc) {
        return UserModel.fromJson({...doc.data(), 'userId': doc.id});
      }).toList();

      // Filter out current user and already-followed users
      final suggestions = users.where((user) {
        return user.userId != currentUserId &&
            !followingIds.contains(user.userId);
      }).toList();

      // Shuffle so suggestions don't always appear in the same order
      suggestions.shuffle();

      return suggestions.take(15).toList();
    } catch (e) {
      debugPrint('Error getting suggested users: $e');
      rethrow;
    }
  }
}
