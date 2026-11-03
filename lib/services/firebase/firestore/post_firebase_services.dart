import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/post_model.dart';

class PostFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'posts';

  //save Post
  Future<void> savePost(PostModel post) async {
    try {
      final Map<String, dynamic> firebaseData = {
        ...post.toJson(),
        'postAddedDate': FieldValue.serverTimestamp(),
      };

      final DocumentReference docRef = await _firestore
          .collection(_collection)
          .add(firebaseData);

      await docRef.update({"id": docRef.id});
    } catch (e) {
      print("Error saving post: $e");
    }
  }

  //get single post
  Future<PostModel?> getPost(String postId) async {
    final doc = await _firestore.collection(_collection).doc(postId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return PostModel.fromJson(doc.data()!);
  }

  //get all post
  Future<List<PostModel>> getAllPosts() async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('postAddedDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => PostModel.fromJson(doc.data())).toList();
  }

  // get post real time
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

  //delete post
  Future<void> deletePost(String postId) async {
    await _firestore.collection(_collection).doc(postId).delete();
  }

  //update post
  Future<void> updatePost(
    String postId,
    Map<String, dynamic> updatedData,
  ) async {
    await _firestore.collection(_collection).doc(postId).update(updatedData);
  }

  //get post by user id
  Future<List<PostModel>> getPostsByUserId(String userId) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('postAddUserId', isEqualTo: userId)
        .orderBy('postAddedDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => PostModel.fromJson(doc.data())).toList();
  }

  // get user post real time
  Stream<List<PostModel>> getPostsByUserIdStream(String userId) {
    return _firestore
        .collection(_collection)
        .where('postAddUserId', isEqualTo: userId)
        .orderBy('postAddedDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromJson(doc.data()))
              .toList();
        });
  }
}
