import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';

import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/view/single_screens/other_user_profile_screen.dart';
import 'package:uniconnect_platform/widgets/comment_widget.dart';

class PostWidget extends StatefulWidget {
  final PostModel postData;

  const PostWidget({super.key, required this.postData});

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  final PostFirebaseServices _postService = PostFirebaseServices();
  final UserFirebaseServices _userService = UserFirebaseServices();

  bool _isUpdatingLike = false;
  bool _isAddingFriend = false;

  // CURRENT FIREBASE USER
  String? get currentUserId {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // TOGGLE LIKE
  Future<void> _toggleLike() async {
    final userId = currentUserId;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (userId == null || currentUser!.isAnonymous) {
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
      await _postService.togglePostLike(widget.postData.id, userId);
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
    final currentUser = FirebaseAuth.instance.currentUser;

    final userId = currentUserId;

    return StreamBuilder<bool>(
      stream: userId == null
          ? null
          : _postService.isPostLikedStream(widget.postData.id, userId),
      initialData: false,
      builder: (context, likeSnapshot) {
        final isLiked = likeSnapshot.data ?? false;

        return StreamBuilder<int>(
          stream: _postService.getPostLikeCountStream(widget.postData.id),
          initialData: widget.postData.postLikeCount,
          builder: (context, countSnapshot) {
            final likeCount =
                countSnapshot.data ?? widget.postData.postLikeCount;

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

  // ADD FRIEND
  Future<void> _addFriend() async {
    final userId = currentUserId;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to add friends")),
      );
      return;
    }

    if (_isAddingFriend) return;

    setState(() {
      _isAddingFriend = true;
    });

    try {
      final result = await _userService.addFriend(
        userId,
        widget.postData.postAddUserId,
      );

      if (!mounted) return;

      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Added to friends successfully!")),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to add friend. Please try again."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAddingFriend = false;
        });
      }
    }
  }

  // ADD FRIEND BUTTON WITH REALTIME STATUS
  Widget _buildAddFriendButton() {
    final userId = currentUserId;

    // HIDE BUTTON FOR OWN POSTS
    if (userId == null || userId == widget.postData.postAddUserId) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<bool>(
      stream: _userService.isFriendStream(
        userId,
        widget.postData.postAddUserId,
      ),
      builder: (context, snapshot) {
        // WAIT FOR FIRESTORE DATA
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        // ALREADY FRIEND - HIDE BUTTON
        if (snapshot.data == true) {
          return const SizedBox.shrink();
        }

        // NOT FRIEND - SHOW BUTTON
        return InkWell(
          onTap: _isAddingFriend ? null : _addFriend,
          child: Container(
            padding: EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(5),
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isAddingFriend)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(
                    Icons.person_add_alt_1,
                    size: 16,
                    color: Colors.green,
                  ),

                const SizedBox(width: 4),

                Text(
                  _isAddingFriend ? "Adding..." : "Add Friend",
                  style: TextTheme.of(context).bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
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
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OtherUserProfileScreen(
                        userId: widget.postData.postAddUserId,
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.grey.shade200,
                  child: ClipOval(
                    child: Image.network(
                      widget.postData.postAddUserPhotoUrl,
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
              ),

              const SizedBox(width: 15),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.3,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OtherUserProfileScreen(
                                  userId: widget.postData.postAddUserId,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            widget.postData.postAddUserName,
                            overflow: TextOverflow.ellipsis,
                            style: TextTheme.of(context).bodyMedium!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // ADD FRIEND BUTTON
                      _buildAddFriendButton(),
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
            widget.postData.postCaption,
            maxLines: 2,
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 20),

          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              widget.postData.postImageUrl,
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
                  bottomSheet(context, widget.postData.id);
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
void bottomSheet(BuildContext context, String postId) async {
  User userData = AuthServices().curruntUserData;

  UserModel? realUser = await UserFirebaseServices().getUser(
    userId: userData.uid,
  );
  showModalBottomSheet(
    context: context,
    builder: (context) {
      return CommentWidget(
        currentUserId: userData.uid,
        currentUserName: realUser!.name,
        currentUserPhotoUrl: userData.photoURL!,
        postId: postId,
      );
    },
  );
}
