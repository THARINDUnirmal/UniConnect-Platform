import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/post_model.dart';

class PostFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'posts';

  // 1. SAVE POST
  Future<void> savePost(PostModel post) async {
    await _firestore.collection(_collection).doc(post.id).set({
      ...post.toJson(),
      'postAddedDate': FieldValue.serverTimestamp(),
    });
  }

  // 2. GET SINGLE POST
  Future<PostModel?> getPost(String postId) async {
    final doc = await _firestore.collection(_collection).doc(postId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return PostModel.fromJson(doc.data()!);
  }

  // 3. GET ALL POSTS (LATEST FIRST)
  Future<List<PostModel>> getAllPosts() async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('postAddedDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => PostModel.fromJson(doc.data())).toList();
  }

  // 4. GET POSTS REAL-TIME (LATEST FIRST)
  Stream<List<PostModel>> getPostsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('postAddedDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromJson(doc.data()))
              .toList();
        });
  }

  // 5. DELETE POST
  Future<void> deletePost(String postId) async {
    await _firestore.collection(_collection).doc(postId).delete();
  }

  // 6. UPDATE POST
  Future<void> updatePost(
    String postId,
    Map<String, dynamic> updatedData,
  ) async {
    await _firestore.collection(_collection).doc(postId).update(updatedData);
  }
}
