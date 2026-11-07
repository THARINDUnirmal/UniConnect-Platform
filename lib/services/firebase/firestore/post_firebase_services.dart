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

      // Get next 20 posts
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

    // Get next 20 posts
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

  // UPDATE POST LIKE COUNT
  Future<void> updatePostLikeCount(String postId, int increment) async {
    try {
      await _firestore.collection(_collection).doc(postId).update({
        'postLikeCount': FieldValue.increment(increment),
      });
    } catch (e) {
      print('Error updating like count: $e');
      rethrow;
    }
  }

  // LIKE POST
  Future<void> likePost(String postId) async {
    await updatePostLikeCount(postId, 1);
  }

  // UNLIKE POST
  Future<void> unlikePost(String postId) async {
    await updatePostLikeCount(postId, -1);
  }

  // GET POSTS BY USER ID - PAGINATION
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
