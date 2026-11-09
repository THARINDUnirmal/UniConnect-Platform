import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';

class PostWidget extends StatefulWidget {
  final String postId;
  final String image;
  final String userName;
  final String postCaption;
  final String userImageUrl;
  final int postLike;

  const PostWidget({
    super.key,
    required this.postId,
    required this.image,
    required this.userName,
    required this.postCaption,
    required this.postLike,
    required this.userImageUrl,
  });

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  final PostFirebaseServices _postService = PostFirebaseServices();

  bool _isUpdatingLike = false;

  // CURRENT FIREBASE USER
  String? get currentUserId {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // TOGGLE LIKE
  Future<void> _toggleLike() async {
    final userId = currentUserId;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to like posts")),
      );
      return;
    }

    if (_isUpdatingLike) return;

    setState(() {
      _isUpdatingLike = true;
    });

    try {
      await _postService.togglePostLike(widget.postId, userId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Unable to update like. Please try again."),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingLike = false;
        });
      }
    }
  }

  // LIKE BUTTON WITH REALTIME STATUS AND COUNT
  Widget _buildLikeButton() {
    final userId = currentUserId;

    return StreamBuilder<bool>(
      stream: userId == null
          ? null
          : _postService.isPostLikedStream(widget.postId, userId),
      initialData: false,
      builder: (context, likeSnapshot) {
        final isLiked = likeSnapshot.data ?? false;

        return StreamBuilder<int>(
          stream: _postService.getPostLikeCountStream(widget.postId),
          initialData: widget.postLike,
          builder: (context, countSnapshot) {
            final likeCount = countSnapshot.data ?? widget.postLike;

            return GestureDetector(
              onTap: _isUpdatingLike ? null : _toggleLike,
              child: Row(
                children: [
                  Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                    color: isLiked ? Colors.red : Colors.black,
                  ),
                  const SizedBox(width: 5),
                  Text("$likeCount"),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // REPORT POST
  void reportPost() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Post reported successfully")));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.grey.shade200,
                child: ClipOval(
                  child: Image.network(
                    widget.userImageUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.person,
                        size: 30,
                        color: Colors.grey.shade500,
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 15),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.3,
                        child: Text(
                          widget.userName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Text(
                        "Follows +",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    "User Name",
                    style: TextStyle(fontSize: 12, color: Colors.black45),
                  ),
                ],
              ),

              const Spacer(),

              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'report') {
                    reportPost();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'report',
                    child: Row(
                      children: [
                        Icon(Icons.flag_outlined, color: Colors.red, size: 20),
                        SizedBox(width: 10),
                        Text("Report Post"),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            widget.postCaption,
            maxLines: 2,
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 20),

          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              widget.image,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return Container(
                  height: 250,
                  width: double.infinity,
                  color: Colors.grey.shade100,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 250,
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 45,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Image unavailable",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLikeButton(),

              InkWell(
                onTap: () {
                  bottomSheet(context);
                },
                child: Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/message-circle.svg",
                      width: 20,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Comment",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const Row(
                children: [
                  Icon(Icons.share, size: 20),
                  SizedBox(width: 10),
                  Text(
                    "Share",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),

              const Icon(Icons.bookmark_add_outlined),
            ],
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

// COMMENTS BOTTOM SHEET
void bottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) {
      return Container(
        width: double.infinity,
        height: 500,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
        ),
        child: const Column(
          children: [
            SizedBox(height: 20),
            Text(
              "Comments",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    },
  );
}
