import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/comment_firebase_services.dart';
import 'package:uniconnect_platform/view/single_screens/other_user_profile_screen.dart';
import 'package:uniconnect_platform/widgets/comment_widget.dart';
import 'package:uniconnect_platform/widgets/report_bottom_sheet.dart';

class PostWidget extends StatefulWidget {
  final PostModel postData;

  const PostWidget({super.key, required this.postData});

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  final PostFirebaseServices _postService = PostFirebaseServices();
  final UserFirebaseServices _userService = UserFirebaseServices();
  final CommentFirebaseServices _commentService = CommentFirebaseServices();

  bool _isUpdatingLike = false;
  bool _isAddingFriend = false;
  bool _isSavingPost = false;

  // CAPTION EXPANSION
  bool _isCaptionExpanded = false;

  // REAL-TIME USER STREAM
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSubscription;

  UserModel userData = UserModel(
    userId: "",
    name: "",
    university: "",
    photoUrl: "",
    bio: "",
    followersCount: 0,
    postCount: 0,
    followingCount: 0,
    savedPost: [],
    backgroundImageUrl: "",
    userEmail: "",
    savedJobs: [],
    userFriends: [],
    isUserVerified: false,
    accountCreateDate: DateTime.now(),
  );

  bool? _isFollowingOverride;

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFEAF5EC);
  static const Color backgroundColor = Color(0xFFF7F9F7);

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // REAL-TIME USER DATA
  void userDataGet() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    _userSubscription?.cancel();

    _userSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.postData.postAddUserId)
        .snapshots()
        .listen(
          (snapshot) {
            if (!mounted || !snapshot.exists) return;

            final data = snapshot.data();

            if (data == null) return;

            data['userId'] = snapshot.id;

            final updatedUser = UserModel.fromJson(data);

            setState(() {
              userData = updatedUser;
            });
          },
          onError: (error) {
            debugPrint("User stream error: $error");
          },
        );
  }

  @override
  void initState() {
    super.initState();
    userDataGet();
  }

  // PROFILE NAVIGATION
  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            OtherUserProfileScreen(userId: widget.postData.postAddUserId),
      ),
    );
  }

  // SHARE POST
  // OPEN SHARE BOTTOM SHEET
  void _showShareOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // TOP HANDLE
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                // TITLE
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Share post",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF202720),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Choose how you want to share this post",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ),

                const SizedBox(height: 20),

                // COPY IMAGE POST LINK
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  leading: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5EC),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.link_rounded,
                      color: primaryGreen,
                      size: 23,
                    ),
                  ),
                  title: const Text(
                    "Copy Image Post Link",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text(
                    "Copy the image URL to your clipboard",
                    style: TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _copyImagePostLink();
                  },
                ),

                const SizedBox(height: 8),

                // WHATSAPP SHARE
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  leading: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F8EE),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.chat_rounded,
                      color: Color(0xFF25D366),
                      size: 23,
                    ),
                  ),
                  title: const Text(
                    "WhatsApp",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text(
                    "Send the image link through WhatsApp",
                    style: TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _shareToWhatsApp();
                  },
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // COPY IMAGE URL
  Future<void> _copyImagePostLink() async {
    final imageUrl = widget.postData.postImageUrl.trim();

    if (imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image link is not available")),
      );
      return;
    }

    try {
      await Clipboard.setData(ClipboardData(text: imageUrl));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Image post link copied successfully!"),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to copy image link")),
      );
    }
  }

  // SHARE IMAGE URL THROUGH WHATSAPP
  Future<void> _shareToWhatsApp() async {
    final imageUrl = widget.postData.postImageUrl.trim();
    final caption = widget.postData.postCaption.trim();

    if (imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image link is not available")),
      );
      return;
    }

    // MESSAGE TO SEND
    final message = caption.isNotEmpty
        ? "👉Uni Connect Platform👈\n$caption\n\n$imageUrl"
        : "👉Uni Connect Platform👈\nCheck out this post!\n\n$imageUrl";

    // WHATSAPP URL
    final whatsappUrl = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(message)}',
    );

    try {
      final launched = await launchUrl(
        whatsappUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unable to open WhatsApp")),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Unable to open WhatsApp")));
    }
  }

  // LIKE FUNCTION

  Future<void> _toggleLike() async {
    final userId = currentUserId;
    final currentUser = FirebaseAuth.instance.currentUser;

    if (userId == null || currentUser == null || currentUser.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to like posts")),
      );
      return;
    }

    if (_isUpdatingLike) return;

    setState(() => _isUpdatingLike = true);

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
        setState(() => _isUpdatingLike = false);
      }
    }
  }

  // LIKE BUTTON
  Widget _buildLikeButton() {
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

            return _actionButton(
              icon: isLiked ? Icons.favorite : Icons.favorite_border,
              label: "$likeCount",
              iconColor: isLiked ? Colors.redAccent : Colors.grey.shade700,
              labelColor: isLiked ? Colors.redAccent : Colors.grey.shade700,
              isLoading: _isUpdatingLike,
              onTap: _toggleLike,
            );
          },
        );
      },
    );
  }

  // FOLLOW / UNFOLLOW FUNCTION
  Future<void> _addFriend() async {
    final userId = currentUserId;
    final currentUser = FirebaseAuth.instance.currentUser;

    if (userId == null || currentUser == null || currentUser.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to follow users")),
      );
      return;
    }

    if (userId == widget.postData.postAddUserId) return;
    if (_isAddingFriend) return;

    setState(() => _isAddingFriend = true);

    try {
      final result = await _userService.toggleFollow(
        userId,
        widget.postData.postAddUserId,
      );

      if (!mounted) return;

      setState(() => _isFollowingOverride = result);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result ? "Following user successfully!" : "Unfollowed user",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to update follow status. Please try again."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAddingFriend = false);
      }
    }
  }

  // FOLLOW BUTTON
  Widget _buildAddFriendButton() {
    final userId = currentUserId;
    final targetUserId = widget.postData.postAddUserId;

    if (userId == null || userId == targetUserId) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<bool>(
      stream: _userService.isFollowingStream(userId, targetUserId),
      builder: (context, snapshot) {
        final isFollowing = _isFollowingOverride ?? (snapshot.data ?? false);

        return GestureDetector(
          onTap: _isAddingFriend ? null : _addFriend,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isAddingFriend)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryGreen,
                    ),
                  )
                else
                  Icon(
                    isFollowing
                        ? Icons.check_rounded
                        : Icons.person_add_alt_1_rounded,
                    size: 16,
                    color: primaryGreen,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // SAVE / UNSAVE POST
  Future<void> _toggleSavePost() async {
    final userId = currentUserId;
    final currentUser = FirebaseAuth.instance.currentUser;

    if (userId == null || currentUser == null || currentUser.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to save posts")),
      );
      return;
    }

    if (_isSavingPost) return;

    setState(() => _isSavingPost = true);

    try {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId);

      final postId = widget.postData.id;

      final isSaved = await FirebaseFirestore.instance.runTransaction<bool>((
        transaction,
      ) async {
        final snapshot = await transaction.get(userRef);

        if (!snapshot.exists) {
          throw Exception("User document not found");
        }

        final data = snapshot.data() as Map<String, dynamic>;
        final savedPosts = List<String>.from(data['savedPost'] ?? []);

        if (savedPosts.contains(postId)) {
          savedPosts.remove(postId);

          transaction.update(userRef, {'savedPost': savedPosts});
          return false;
        } else {
          savedPosts.add(postId);

          transaction.update(userRef, {'savedPost': savedPosts});
          return true;
        }
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSaved
                ? "Post saved successfully!"
                : "Post removed from saved posts",
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to save post. Please try again.")),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingPost = false);
      }
    }
  }

  // SAVE BUTTON WITH REALTIME STATE
  Widget _buildSaveButton() {
    final userId = currentUserId;

    if (userId == null) {
      return IconButton(
        onPressed: _toggleSavePost,
        icon: Icon(
          Icons.bookmark_border_rounded,
          color: Colors.grey.shade700,
          size: 21,
        ),
        tooltip: "Save post",
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final savedPosts = List<String>.from(data?['savedPost'] ?? []);
        final isSaved = savedPosts.contains(widget.postData.id);

        return IconButton(
          onPressed: _isSavingPost ? null : _toggleSavePost,
          icon: _isSavingPost
              ? SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primaryGreen,
                  ),
                )
              : Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? primaryGreen : Colors.grey.shade700,
                  size: 21,
                ),
          tooltip: isSaved ? "Remove saved post" : "Save post",
        );
      },
    );
  }

  // POST HEADER
  Widget _buildPostHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _openProfile,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: primaryGreen.withOpacity(0.35),
                width: 1.5,
              ),
            ),
            child: CircleAvatar(
              radius: 23,
              backgroundColor: lightGreen,
              child: ClipOval(
                child: Image.network(
                  userData.photoUrl,
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.person_rounded,
                      color: primaryGreen,
                      size: 25,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _openProfile,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.55,
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                userData.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                  color: Color(0xFF18241E),
                                ),
                              ),
                            ),
                            // Show badge only when verified
                            if (userData.isUserVerified) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.verified_rounded,
                                size: 20,
                                color: AppColors.appLightGreenColor,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Icon(
                    Icons.public_rounded,
                    size: 13,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "UniConnect community",
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildAddFriendButton(),
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_horiz_rounded, color: Colors.grey.shade700),
          padding: EdgeInsets.zero,
          tooltip: "More options",
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          onSelected: (value) {
            if (value == 'report') {
              ReportBottomSheet.show(context, widget.postData);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: Colors.redAccent, size: 19),
                  SizedBox(width: 10),
                  Text("Report Post"),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // POST CAPTION WITH SEE MORE / SEE LESS
  Widget _buildCaption() {
    final caption = widget.postData.postCaption.trim();

    if (caption.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: Text(
              caption,
              maxLines: _isCaptionExpanded ? null : 2,
              overflow: _isCaptionExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Color(0xFF303630),
              ),
            ),
          ),
          if (caption.length > 100)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isCaptionExpanded = !_isCaptionExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _isCaptionExpanded ? "See less" : "See more",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // POST IMAGE
  Widget _buildPostImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1.15,
        child: Image.network(
          widget.postData.postImageUrl,
          width: double.infinity,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;

            return Container(
              color: backgroundColor,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: primaryGreen.withOpacity(0.6),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey.shade100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: 45,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Image unavailable",
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ACTION BUTTON
  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
    Color? labelColor,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: iconColor ?? primaryGreen,
                ),
              )
            else
              Icon(icon, size: 20, color: iconColor ?? Colors.grey.shade700),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: labelColor ?? Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // COMMENT BUTTON
  Widget _buildCommentButton() {
    return StreamBuilder<int>(
      stream: _commentService.getCommentCountStream(widget.postData.id),
      initialData: 0,
      builder: (context, snapshot) {
        final commentCount = snapshot.data ?? 0;

        return InkWell(
          onTap: () => bottomSheet(context, widget.postData.id),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mode_comment_outlined,
                          size: 19,
                          color: Colors.grey.shade700,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "Comment",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    Transform.translate(
                      offset: const Offset(70, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F3E7).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "$commentCount",
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // POST ACTIONS
  Widget _buildPostActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLikeButton(),
          _buildCommentButton(),
          _actionButton(
            icon: Icons.share_outlined,
            label: "Share",
            onTap: _showShareOptions,
          ),

          _buildSaveButton(),
        ],
      ),
    );
  }

  // MAIN BUILD
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEDEFED), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPostHeader(),
            _buildCaption(),
            _buildPostImage(),
            const SizedBox(height: 8),
            _buildPostActions(),
          ],
        ),
      ),
    );
  }
}

// COMMENTS BOTTOM SHEET
void bottomSheet(BuildContext context, String postId) async {
  User? userData = AuthServices().curruntUserData;

  if (userData == null) return;

  UserModel? realUser = await UserFirebaseServices().getUser(
    userId: userData.uid,
  );

  if (!context.mounted || realUser == null) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: CommentWidget(
              currentUserId: userData.uid,
              currentUserName: realUser.name,
              currentUserPhotoUrl: userData.photoURL ?? "",
              postId: postId,
            ),
          ),
        ),
      );
    },
  );
}
