import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/user_model.dart';

class UserFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'users';

  // SAVE USER
  // Create the user document only if it does not already exist.
  // This prevents login from overwriting edited profile information.
  Future<void> saveUser(UserModel user) async {
    try {
      final userRef = _firestore.collection(_collection).doc(user.userId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userRef);

        if (!snapshot.exists) {
          final Map<String, dynamic> userData = user.toJson();

          userData['nameSearch'] = user.name.trim().toLowerCase();
          userData['accountCreateDate'] = FieldValue.serverTimestamp();

          transaction.set(userRef, userData);
        }
      });

      debugPrint('User saved/verified successfully: ${user.userId}');
    } catch (e) {
      debugPrint('Save user error: $e');
      rethrow;
    }
  }

  // GET USER
  Future<UserModel?> getUser({required String userId}) async {
    final doc = await _firestore.collection(_collection).doc(userId).get();

    if (doc.exists && doc.data() != null) {
      return UserModel.fromJson({...doc.data()!, 'userId': doc.id});
    }

    return null;
  }

  // DELETE USER
  Future<void> deleteUser(String userId) async {
    await _firestore.collection(_collection).doc(userId).delete();
  }

  // UPDATE USER
  Future<void> updateUser(
    String userId,
    Map<String, dynamic> updatedData,
  ) async {
    try {
      final Map<String, dynamic> data = Map<String, dynamic>.from(updatedData);

      if (data.containsKey('name')) {
        data['nameSearch'] = (data['name'] ?? '')
            .toString()
            .trim()
            .toLowerCase();
      }

      await _firestore
          .collection(_collection)
          .doc(userId)
          .set(data, SetOptions(merge: true));

      debugPrint('User updated successfully!');
      debugPrint('User ID: $userId');
      debugPrint('Updated fields: ${data.keys.toList()}');
    } catch (e) {
      debugPrint('Update user error: $e');
      rethrow;
    }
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
      debugPrint('Error searching users: $e');
      rethrow;
    }
  }

  // CHECK FRIEND STATUS REALTIME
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
  Future<bool> toggleFollow(String currentUserId, String targetUserId) async {
    if (currentUserId.trim().isEmpty || targetUserId.trim().isEmpty) {
      throw Exception('User IDs cannot be empty');
    }

    if (currentUserId == targetUserId) return false;

    final currentRef = _firestore.collection(_collection).doc(currentUserId);

    final targetRef = _firestore.collection(_collection).doc(targetUserId);

    return _firestore.runTransaction<bool>((transaction) async {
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

  // COMPATIBILITY HELPER
  Future<bool> addFriend(String currentUserId, String friendUserId) {
    return toggleFollow(currentUserId, friendUserId);
  }

  // GET FRIEND COUNT
  Future<int> getFriendCount({required String currentUserId}) async {
    try {
      UserModel? userData = await getUser(userId: currentUserId);

      if (userData == null) return 0;

      return userData.userFriends.length;
    } catch (error) {
      debugPrint('Error getting friend count: $error');
      return 0;
    }
  }

  // GET PEOPLE YOU MAY KNOW
  Future<List<UserModel>> getSuggestedUsers({
    required String currentUserId,
  }) async {
    try {
      final currentUser = await getUser(userId: currentUserId);

      if (currentUser == null) return [];

      final followingIds = currentUser.following;

      final snapshot = await _firestore.collection(_collection).limit(60).get();

      final List<UserModel> users = snapshot.docs.map((doc) {
        return UserModel.fromJson({...doc.data(), 'userId': doc.id});
      }).toList();

      final suggestions = users.where((user) {
        return user.userId != currentUserId &&
            !followingIds.contains(user.userId);
      }).toList();

      suggestions.shuffle();

      return suggestions.take(15).toList();
    } catch (e) {
      debugPrint('Error getting suggested users: $e');
      rethrow;
    }
  }
}
