import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/post_page.dart';

class PostFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'posts';

  static const int pageSize = 20;

  // SAVE POST
  Future<void> savePost(PostModel post) async {
    try {
      final docRef = _firestore.collection(_collection).doc();

      await docRef.set({
        ...post.toJson(),
        'id': docRef.id,
        'postAddedDate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving post: $e');
      rethrow;
    }
  }

  // GET SINGLE POST
  Future<PostModel?> getPost(String postId) async {
    final doc = await _firestore.collection(_collection).doc(postId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return PostModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  // GET ALL POSTS - PAGINATION (20 BY 20)
  Future<PostPage> getAllPosts({
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_collection)
          .orderBy('postAddedDate', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.limit(pageSize).get();

      final posts = snapshot.docs.map((doc) {
        return PostModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      return PostPage(
        posts: posts,
        lastDocument: snapshot.docs.isNotEmpty
            ? snapshot.docs.last
            : lastDocument,
        hasMore: snapshot.docs.length == pageSize,
      );
    } catch (e) {
      print('Error getting posts: $e');
      rethrow;
    }
  }

  // GET POSTS REALTIME - PAGINATION (20 BY 20)
  Stream<PostPage> getPostsStream({
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(_collection)
        .orderBy('postAddedDate', descending: true);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return query.limit(pageSize).snapshots().map((snapshot) {
      final posts = snapshot.docs.map((doc) {
        return PostModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      return PostPage(
        posts: posts,
        lastDocument: snapshot.docs.isNotEmpty
            ? snapshot.docs.last
            : lastDocument,
        hasMore: snapshot.docs.length == pageSize,
      );
    });
  }

  // DELETE POST
  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection(_collection).doc(postId).delete();
    } catch (e) {
      print('Error deleting post: $e');
      rethrow;
    }
  }

  // UPDATE POST DATA
  Future<void> updatePost(
    String postId,
    Map<String, dynamic> updatedData,
  ) async {
    try {
      await _firestore.collection(_collection).doc(postId).update(updatedData);
    } catch (e) {
      print('Error updating post: $e');
      rethrow;
    }
  }

  // ==========================================
  // LIKE SYSTEM
  // ==========================================

  // TOGGLE POST LIKE / UNLIKE
  // Returns true = Liked, false = Unliked
  Future<bool> togglePostLike(String postId, String userId) async {
    try {
      if (userId.isEmpty) {
        throw Exception('User ID cannot be empty');
      }

      final postRef = _firestore.collection(_collection).doc(postId);
      final likeRef = postRef.collection('likes').doc(userId);

      return await _firestore.runTransaction<bool>((transaction) async {
        final likeSnapshot = await transaction.get(likeRef);
        final postSnapshot = await transaction.get(postRef);

        if (!postSnapshot.exists) {
          throw Exception('Post does not exist');
        }

        if (likeSnapshot.exists) {
          // ALREADY LIKED - UNLIKE
          transaction.delete(likeRef);

          transaction.update(postRef, {
            'postLikeCount': FieldValue.increment(-1),
          });

          return false;
        } else {
          // NOT LIKED - LIKE
          transaction.set(likeRef, {
            'userId': userId,
            'likedAt': FieldValue.serverTimestamp(),
          });

          transaction.update(postRef, {
            'postLikeCount': FieldValue.increment(1),
          });

          return true;
        }
      });
    } catch (e) {
      print('Error toggling post like: $e');
      rethrow;
    }
  }

  // CHECK WHETHER USER LIKED THE POST
  Future<bool> isPostLiked(String postId, String userId) async {
    try {
      final likeDoc = await _firestore
          .collection(_collection)
          .doc(postId)
          .collection('likes')
          .doc(userId)
          .get();

      return likeDoc.exists;
    } catch (e) {
      print('Error checking post like: $e');
      rethrow;
    }
  }

  // REALTIME LIKE STATUS
  Stream<bool> isPostLikedStream(String postId, String userId) {
    return _firestore
        .collection(_collection)
        .doc(postId)
        .collection('likes')
        .doc(userId)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  // REALTIME LIKE COUNT
  Stream<int> getPostLikeCountStream(String postId) {
    return _firestore.collection(_collection).doc(postId).snapshots().map((
      snapshot,
    ) {
      final data = snapshot.data();
      return (data?['postLikeCount'] as num?)?.toInt() ?? 0;
    });
  }

  // ==========================================
  // GET POSTS BY USER ID - PAGINATION
  // ==========================================

  Future<PostPage> getPostsByUserId(
    String userId, {
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_collection)
          .where('postAddUserId', isEqualTo: userId)
          .orderBy('postAddedDate', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.limit(pageSize).get();

      final posts = snapshot.docs.map((doc) {
        return PostModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      return PostPage(
        posts: posts,
        lastDocument: snapshot.docs.isNotEmpty
            ? snapshot.docs.last
            : lastDocument,
        hasMore: snapshot.docs.length == pageSize,
      );
    } catch (e) {
      print('Error getting user posts: $e');
      rethrow;
    }
  }

  // GET USER POSTS REALTIME - PAGINATION
  Stream<PostPage> getPostsByUserIdStream(
    String userId, {
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(_collection)
        .where('postAddUserId', isEqualTo: userId)
        .orderBy('postAddedDate', descending: true);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return query.limit(pageSize).snapshots().map((snapshot) {
      final posts = snapshot.docs.map((doc) {
        return PostModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      return PostPage(
        posts: posts,
        lastDocument: snapshot.docs.isNotEmpty
            ? snapshot.docs.last
            : lastDocument,
        hasMore: snapshot.docs.length == pageSize,
      );
    });
  }
}
