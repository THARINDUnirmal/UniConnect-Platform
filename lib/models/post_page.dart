import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/post_model.dart';

class PostPage {
  final List<PostModel> posts;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;

  PostPage({
    required this.posts,
    required this.lastDocument,
    required this.hasMore,
  });
}
