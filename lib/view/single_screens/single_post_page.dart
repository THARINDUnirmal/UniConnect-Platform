import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/download/download_service.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/widgets/report_bottom_sheet.dart';

class SinglePostPage extends StatefulWidget {
  final PostModel post;

  const SinglePostPage({super.key, required this.post});

  @override
  State<SinglePostPage> createState() => _SinglePostPageState();
}

class _SinglePostPageState extends State<SinglePostPage> {
  bool _isDeleting = false;

  static const Color primaryGreen = Color(0xFF2E7D32);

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

  // REAL-TIME USER DATA
  void userDataGet() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    _userSubscription?.cancel();

    _userSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.post.postAddUserId)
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

  bool get _isOwner {
    return AuthServices().curruntUserData.uid == widget.post.postAddUserId;
  }

  // DOWNLOAD POST IMAGE
  void _downloadPost() {
    DownloadService.downloadImage(context, widget.post.postImageUrl);
  }

  // REPORT POST

  void _reportPost() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Report functionality will be available soon."),
      ),
    );
  }

  // EDIT POST
  void _editPost() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Edit post functionality is not available yet."),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    userDataGet();
  }

  // DELETE CONFIRMATION
  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  "Delete this post?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF222722),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "This post will be permanently removed. You can't undo this action.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black87,
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text(
                            textAlign: TextAlign.center,
                            "Delete Post",
                            style: TextStyle(fontWeight: FontWeight.w700),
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

    if (shouldDelete != true || !mounted) return;

    await _deletePost();
  }

  // DELETE POST

  Future<void> _deletePost() async {
    if (_isDeleting) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await PostFirebaseServices().deletePost(widget.post.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Post deleted successfully")),
      );

      Navigator.pop(context);
      setState(() {});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to delete post. Please try again."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  // TOP BAR

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: Row(
          children: [
            _topButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),

            const SizedBox(width: 12),

            const Expanded(
              child: Text(
                "Post Preview",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            _topButton(icon: Icons.download_rounded, onTap: _downloadPost),

            const SizedBox(width: 8),

            _buildMoreMenu(),
          ],
        ),
      ),
    );
  }

  Widget _topButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.white.withOpacity(0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }

  // MORE MENU
  Widget _buildMoreMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
      color: const Color(0xFF252525),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      onSelected: (value) {
        switch (value) {
          case 'report':
            ReportBottomSheet.show(context, widget.post);
            break;
          case 'delete':
            _confirmDelete();
            break;
          case 'edit':
            _editPost();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'report',
          child: const Row(
            children: [
              Icon(Icons.flag_outlined, color: Colors.orangeAccent, size: 19),
              SizedBox(width: 10),
              Text("Report Post", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),

        if (_isOwner)
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, color: Colors.white70, size: 19),
                SizedBox(width: 10),
                Text("Edit Post", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),

        if (_isOwner)
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                  size: 19,
                ),
                SizedBox(width: 10),
                Text("Delete Post", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
      ],
    );
  }

  // POST IMAGE
  Widget _buildPostImage() {
    return Positioned.fill(
      child: Center(
        child: Image.network(
          widget.post.postImageUrl,
          fit: BoxFit.contain,
          width: double.infinity,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;

            return const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
                strokeWidth: 2.5,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: 60,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Unable to load image",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // GRADIENT OVERLAY

  Widget _buildGradientOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.18, 0.48, 1.0],
              colors: [
                Colors.black.withOpacity(0.55),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withOpacity(0.90),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // POST INFORMATION
  Widget _buildPostInformation() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // USER INFORMATION
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.7),
                        width: 1.5,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 23,
                      backgroundColor: Colors.grey.shade800,
                      child: ClipOval(
                        child: Image.network(
                          userData.photoUrl,
                          width: 46,
                          height: 46,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              color: Colors.white70,
                              size: 27,
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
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
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    // Show badge only when verified
                                    if (userData.isUserVerified) ...[
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 18,
                                        color: AppColors.appLightGreenColor,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 5),

                        Row(
                          children: [
                            Icon(
                              Icons.public_rounded,
                              size: 13,
                              color: Colors.white.withOpacity(0.7),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                widget.post.postAddedDate.toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.eco_outlined, size: 14, color: Colors.white),
                        SizedBox(width: 5),
                        Text(
                          "UniConnect",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // CAPTION
              if (widget.post.postCaption.trim().isNotEmpty) ...[
                const SizedBox(height: 15),
                Text(
                  widget.post.postCaption,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // FULL SCREEN POST IMAGE
          _buildPostImage(),

          // DARK GRADIENT
          _buildGradientOverlay(),

          // TOP APP BAR
          Positioned(top: 0, left: 0, right: 0, child: _buildTopBar()),

          // BOTTOM POST INFORMATION
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildPostInformation(),
          ),

          // DELETE LOADING OVERLAY
          if (_isDeleting)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.55),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 15),
                      Text(
                        "Deleting post...",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
