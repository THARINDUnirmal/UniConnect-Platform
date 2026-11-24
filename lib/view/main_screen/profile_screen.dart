import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/view/settings/settings_screen.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/main_screen/edit_profile.dart';
import 'package:uniconnect_platform/view/single_screens/single_post_page.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int selectedTab = 0;

  User currentUser = AuthServices().curruntUserData;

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

  final ScrollController _scrollController = ScrollController();

  // REAL-TIME USER STREAM
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSubscription;

  List<PostModel> posts = [];
  List<PostModel> savedPosts = [];

  bool isSavedLoading = false;
  bool savedPostsLoaded = false;

  DocumentSnapshot<Map<String, dynamic>>? lastDocument;

  bool isLoading = false;
  bool hasMore = true;

  final List<String> tabTitles = ["Posts", "Reels", "Saved"];

  // REAL-TIME USER DATA
  void userDataGet() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    _userSubscription?.cancel();

    _userSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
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

  Future<void> _openSocialLink(String value) async {
    if (value.trim().isEmpty) return;

    String url = value.trim();

    if (!url.startsWith('https://') && !url.startsWith('http://')) {
      url = 'https://$url';
    }

    final uri = Uri.tryParse(url);

    if (uri == null || !await canLaunchUrl(uri)) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open this link')));

      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildSocialLinks() {
    final linkedin = userData.linkedinUrl;
    final github = userData.githubUrl;

    if (linkedin.isEmpty && github.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          if (linkedin.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _openSocialLink(linkedin),
              icon: const Icon(Icons.work_outline_rounded, size: 17),
              label: const Text('LinkedIn'),
            ),

          if (github.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _openSocialLink(github),
              icon: const Icon(Icons.code_rounded, size: 17),
              label: const Text('GitHub'),
            ),
        ],
      ),
    );
  }

  // LOAD SAVED POSTS
  Future<void> loadSavedPosts() async {
    if (isSavedLoading || savedPostsLoaded) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => isSavedLoading = true);

    try {
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final rawSavedIds = userSnapshot.data()?['savedPost'];

      final savedIds = rawSavedIds is List
          ? rawSavedIds
                .map((id) => id.toString())
                .where((id) => id.isNotEmpty)
                .toList()
          : <String>[];

      final loaded = <PostModel>[];

      for (final postId in savedIds) {
        final post = await PostFirebaseServices().getPost(postId);

        if (post != null) {
          loaded.add(post);
        }
      }

      if (!mounted) return;

      setState(() {
        savedPosts = loaded;
        savedPostsLoaded = true;
      });
    } catch (e) {
      debugPrint('Error loading saved posts: $e');
    } finally {
      if (mounted) {
        setState(() => isSavedLoading = false);
      }
    }
  }

  // USER POSTS PAGINATION
  Future<void> loadPosts() async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    try {
      final result = await PostFirebaseServices().getPostsByUserId(
        currentUser.uid,
        lastDocument: lastDocument,
      );

      if (!mounted) return;

      setState(() {
        posts.addAll(result.posts);
        lastDocument = result.lastDocument;
        hasMore = result.hasMore;
      });
    } catch (e) {
      debugPrint("Error loading profile posts: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      loadPosts();
    }
  }

  @override
  void initState() {
    super.initState();

    // Listen to Firestore user document
    userDataGet();

    loadPosts();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    // Cancel Firestore stream
    _userSubscription?.cancel();

    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAnonymous = currentUser.isAnonymous;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            _buildProfileHeader(),
            _buildProfileInformation(),
            _buildSocialLinks(),
            _buildStats(),
            _buildEditButton(),
            _buildTabs(),
            _buildTabContent(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final isAnonymous = currentUser.isAnonymous;

    final coverImage = isAnonymous
        ? "https://th.bing.com/th/id/OIP.kUBnA1VrEWVcLTKA51HlkwHaHa?w=199&h=199&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3"
        : "https://images.unsplash.com/photo-1623631484725-fef26b75b402?w=1200&auto=format&fit=crop&q=80";

    final profileImage = isAnonymous
        ? "https://th.bing.com/th/id/OIP.vmoycMUOmbcs0Vw-1iIdVAHaHa?w=176&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3"
        : userData.photoUrl.isEmpty
        ? "https://www.bing.com/th/id/OIP.dDKYQqVBsG1tIt2uJzEJHwHaHa?w=193&h=193&c=8&rs=1&qlt=90&o=6&dpr=1.3&pid=ImgAns&rm=2"
        : userData.photoUrl;

    return SizedBox(
      height: 245,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // COVER
          Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(coverImage),
                fit: isAnonymous ? BoxFit.contain : BoxFit.cover,
              ),
            ),
          ),

          // DARK GRADIENT
          Container(
            height: 210,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.15),
                  Colors.black.withOpacity(0.45),
                ],
              ),
            ),
          ),

          Positioned(
            top: 48,
            right: 18,
            child: _iconButton(
              icon: Icons.settings_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(userData: userData),
                  ),
                );
              },
            ),
          ),

          Positioned(
            bottom: 0,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: NetworkImage(profileImage),
              ),
            ),
          ),

          // ONLINE / PROFILE DECORATION
          Positioned(
            left: 91,
            bottom: 8,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.appLightGreenColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PROFILE INFORMATION
  Widget _buildProfileInformation() {
    final isAnonymous = currentUser.isAnonymous;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          isAnonymous ? "Anonymous User" : userData.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: Color(0xFF18241E),
                          ),
                        ),
                      ),

                      // Show badge only when verified
                      if (!isAnonymous && userData.isUserVerified) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.verified_rounded,
                          size: 21,
                          color: AppColors.appLightGreenColor,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // BIO
          Text(
            isAnonymous
                ? "Anonymous Bio"
                : userData.bio.isEmpty
                ? "Add something about yourself ✨"
                : userData.bio,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.grey.shade700,
            ),
          ),

          const SizedBox(height: 15),

          // LOCATION
          _profileInfoRow(
            icon: Icons.location_on_outlined,
            text: "Homagama, Sri Lanka",
          ),

          const SizedBox(height: 8),

          // UNIVERSITY
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.school_outlined,
                size: 19,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userData.university.isEmpty
                          ? 'University data not found'
                          : userData.university,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF343D38),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      userData.faculty.isEmpty
                          ? "Faculty data not found"
                          : "Faculty of ${userData.faculty}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _profileInfoRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, size: 19, color: Colors.grey.shade600),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
        ),
      ],
    );
  }

  // PROFILE STATISTICS
  Widget _buildStats() {
    final isAnonymous = currentUser.isAnonymous;

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 22, 18, 0),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _statItem(
              isAnonymous ? "0" : posts.length.toString(),
              "Posts",
            ),
          ),
          _statDivider(),
          Expanded(
            child: _statItem(
              isAnonymous ? "0" : userData.followersCount.toString(),
              "Followers",
            ),
          ),
          _statDivider(),
          Expanded(
            child: _statItem(
              isAnonymous ? "0" : userData.followingCount.toString(),
              "Following",
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String count, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF17241C),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _statDivider() {
    return Container(height: 35, width: 1, color: Colors.grey.shade200);
  }

  // EDIT PROFILE BUTTON
  Widget _buildEditButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditProfile(userData: userData),
              ),
            );

            if (result == true) {
              // Stream automatically updates user data.
              // No additional fetch required.
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.appDarkGreenColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.edit_outlined, size: 18),
              SizedBox(width: 8),
              Text(
                "Edit Profile",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PROFILE TABS
  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(tabTitles.length, (index) {
          final isSelected = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => selectedTab = index);

                if (index == 2) {
                  loadSavedPosts();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      index == 0
                          ? Icons.grid_view_rounded
                          : index == 1
                          ? Icons.play_circle_outline_rounded
                          : Icons.bookmark_border_rounded,
                      size: 17,
                      color: isSelected
                          ? AppColors.appDarkGreenColor
                          : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tabTitles[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.appDarkGreenColor
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // TAB CONTENT
  Widget _buildTabContent() {
    if (selectedTab == 0) {
      if (posts.isEmpty && isLoading) {
        return const Padding(
          padding: EdgeInsets.all(45),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (posts.isEmpty) {
        return _emptyState(
          icon: Icons.photo_library_outlined,
          title: "No posts yet",
          description: "Your posts will appear here when you share something.",
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 3;

          if (constraints.maxWidth >= 900) {
            crossAxisCount = 5;
          } else if (constraints.maxWidth >= 600) {
            crossAxisCount = 4;
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              childAspectRatio: 0.88,
            ),
            itemCount: posts.length + (isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == posts.length) {
                return const Center(child: CircularProgressIndicator());
              }

              final post = posts[index];

              return _postGridItem(post);
            },
          );
        },
      );
    }

    // REELS
    if (selectedTab == 1) {
      return _emptyState(
        icon: Icons.video_library_outlined,
        title: "No reels yet",
        description: "Your reels will appear here.",
      );
    }

    // SAVED POSTS
    if (isSavedLoading && savedPosts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(45),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (savedPosts.isEmpty) {
      return _emptyState(
        icon: Icons.bookmark_border_rounded,
        title: "No saved posts",
        description: "Posts you save will be shown here.",
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 3;

        if (constraints.maxWidth >= 900) {
          crossAxisCount = 5;
        } else if (constraints.maxWidth >= 600) {
          crossAxisCount = 4;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 5,
            mainAxisSpacing: 5,
            childAspectRatio: 0.88,
          ),
          itemCount: savedPosts.length,
          itemBuilder: (context, index) {
            return _postGridItem(savedPosts[index]);
          },
        );
      },
    );
  }

  // POST GRID ITEM
  Widget _postGridItem(PostModel post) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SinglePostPage(post: post)),
          );
        },
        child: Container(
          color: Colors.grey.shade100,
          child: post.postImageUrl.isNotEmpty
              ? Image.network(
                  post.postImageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.grey.shade400,
                      size: 30,
                    );
                  },
                )
              : Icon(
                  Icons.image_outlined,
                  color: Colors.grey.shade400,
                  size: 30,
                ),
        ),
      ),
    );
  }

  // EMPTY STATE
  Widget _emptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 25),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.appLightGreenColor.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: AppColors.appDarkGreenColor),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF26332A),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // SMALL ICON BUTTON
  Widget _iconButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.white.withOpacity(0.95),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, size: 21, color: const Color(0xFF23352A)),
        ),
      ),
    );
  }
}
