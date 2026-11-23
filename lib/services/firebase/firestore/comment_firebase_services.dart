import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/comment_model.dart';

class CommentFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ADD COMMENT
  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    required String userPhotoUrl,
    required String commentText,
  }) async {
    try {
      final commentRef = _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc();

      final comment = CommentModel(
        id: commentRef.id,
        userId: userId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        commentText: commentText.trim(),
      );

      await commentRef.set(comment.toJson());
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  // GET REALTIME COMMENTS
  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return CommentModel.fromJson(doc.data(), doc.id);
          }).toList();
        });
  }

  // GET REALTIME COMMENT COUNT
  Stream<int> getCommentCountStream(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // DELETE OWN COMMENT
  Future<void> deleteComment({
    required String postId,
    required String commentId,
    required String userId,
  }) async {
    try {
      final commentRef = _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId);

      final commentDoc = await commentRef.get();

      if (!commentDoc.exists) {
        throw Exception('Comment not found');
      }

      if (commentDoc.data()?['userId'] != userId) {
        throw Exception('You can only delete your own comments');
      }

      await commentRef.delete();
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }
}
