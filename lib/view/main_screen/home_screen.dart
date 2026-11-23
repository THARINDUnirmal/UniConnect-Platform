import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/post_page.dart';

import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/view/ai_chat_screen/chat_screen.dart';

import 'package:uniconnect_platform/view/single_screens/animated_button.dart';
import 'package:uniconnect_platform/view/single_screens/notifications_screen.dart';
import 'package:uniconnect_platform/view/single_screens/search_screen.dart';
import 'package:uniconnect_platform/view/single_screens/single_post_page.dart';

import 'package:uniconnect_platform/widgets/post_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFEAF5EC);
  static const Color backgroundColor = Color(0xFFF7F9F7);

  // FIREBASE
  final PostFirebaseServices _postServices = PostFirebaseServices();

  final ScrollController _scrollController = ScrollController();

  List<PostModel> posts = [];

  DocumentSnapshot<Map<String, dynamic>>? lastDocument;

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    getPosts();

    _scrollController.addListener(_scrollListener);
  }

  // LOAD PUBLIC POSTS ONLY
  Future<void> getPosts() async {
    if (isLoadingMore || !hasMore) return;

    setState(() {
      if (posts.isEmpty) {
        isLoading = true;
      } else {
        isLoadingMore = true;
      }

      isLoadingMore = true;
      errorMessage = null;
    });

    try {
      List<PostModel> publicPosts = [];

      // Continue loading pages until public posts are found
      // or there are no more Firestore documents.
      while (publicPosts.isEmpty && hasMore) {
        PostPage postPage = await _postServices.getAllPosts(
          lastDocument: lastDocument,
        );

        if (!mounted) return;

        lastDocument = postPage.lastDocument;
        hasMore = postPage.hasMore;

        // FILTER POSTS BY VISIBILITY
        publicPosts = postPage.posts.where((post) {
          return post.postVisibility.toLowerCase() == 'public';
        }).toList();

        // Private posts are skipped.
        // If this page contains only private posts,
        // the loop loads the next page automatically.
      }

      if (!mounted) return;

      setState(() {
        posts.addAll(publicPosts);
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load posts. Please try again.';
      });

      debugPrint('Error loading posts: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    }
  }

  // SCROLL LISTENER
  void _scrollListener() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 400) {
      getPosts();
    }
  }

  // REFRESH
  Future<void> refreshPosts() async {
    if (isLoadingMore) return;

    setState(() {
      posts.clear();
      lastDocument = null;
      hasMore = true;
      errorMessage = null;
    });

    await getPosts();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryGreen,
          backgroundColor: Colors.white,
          displacement: 50,
          onRefresh: refreshPosts,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      _buildHeader(),

                      const SizedBox(height: 20),

                      _buildSearchAndChat(),

                      const SizedBox(height: 22),

                      _buildFeedHeader(),

                      const SizedBox(height: 12),

                      _buildFeed(),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.7,
          height: MediaQuery.of(context).size.height * 0.1,
          child: Transform.translate(
            offset: Offset(-65, 13),
            child: Image.asset(
              "assets/images/uni connect text.png",
              width: MediaQuery.of(context).size.width * 0.8,
              fit: BoxFit.cover,
            ),
          ),
        ),

        Spacer(),

        _iconButton(
          icon: Icons.notifications_none_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationsScreen()),
            );
          },
          showBadge: true,
        ),
      ],
    );
  }

  Widget _iconButton({
    required IconData icon,
    required VoidCallback onTap,
    bool showBadge = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.black87, size: 23),
            if (showBadge)
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // SEARCH & CHAT
  Widget _buildSearchAndChat() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchScreen()),
              );
            },
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade500,
                    size: 23,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Search people, posts...",
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.tune_rounded,
                    color: Colors.grey.shade400,
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ChatScreen()),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(child: AnimatedButton()),
          ),
        ),
      ],
    );
  }

  // FEED HEADER
  Widget _buildFeedHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Your Feed",
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 5),
            Text(
              "Discover what's happening around you",
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ],
    );
  }

  // FEED
  Widget _buildFeed() {
    // INITIAL LOADING
    if (isLoading && posts.isEmpty) {
      return _buildLoadingState();
    }

    // INITIAL ERROR
    if (errorMessage != null && posts.isEmpty) {
      return _buildErrorState();
    }

    // EMPTY FEED
    if (posts.isEmpty) {
      return _buildEmptyState();
    }

    // POSTS
    return Column(
      children: [
        ...posts.map((post) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SinglePostPage(post: post),
                  ),
                );
              },
              child: PostWidget(postData: post),
            ),
          );
        }),

        // LOAD MORE
        if (isLoadingMore) _buildLoadMoreIndicator(),

        // PAGINATION ERROR
        if (errorMessage != null && posts.isNotEmpty) _buildLoadMoreError(),

        // END OF FEED
        if (!hasMore && posts.isNotEmpty) _buildEndOfFeed(),
      ],
    );
  }

  // LOADING STATE
  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Container(
              width: 65,
              height: 65,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGreen,
                shape: BoxShape.circle,
              ),
              child: const CircularProgressIndicator(
                color: primaryGreen,
                strokeWidth: 3,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Loading your feed...",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          Text(
            "Finding something interesting for you",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ERROR STATE
  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 30),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Oops! Something went wrong",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage ?? "Unable to load posts",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: getPosts,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Try again"),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 30),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.dynamic_feed_rounded,
              color: primaryGreen,
              size: 35,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "Your feed is quiet",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "There are no posts to show right now.\nPull down to refresh and check again!",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          TextButton.icon(
            onPressed: refreshPosts,
            icon: const Icon(Icons.refresh_rounded, color: primaryGreen),
            label: const Text(
              "Refresh feed",
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // LOAD MORE INDICATOR
  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 25),
      child: Column(
        children: [
          const SizedBox(
            width: 25,
            height: 25,
            child: CircularProgressIndicator(
              color: primaryGreen,
              strokeWidth: 2.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Loading more posts...",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // LOAD MORE ERROR
  Widget _buildLoadMoreError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Text(
            errorMessage ?? "Something went wrong",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: getPosts,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Load more posts"),
            style: TextButton.styleFrom(foregroundColor: primaryGreen),
          ),
        ],
      ),
    );
  }

  // END OF FEED
  Widget _buildEndOfFeed() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 35, height: 1, color: Colors.grey.shade300),
          const SizedBox(width: 12),
          Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.grey.shade500,
            size: 17,
          ),
          const SizedBox(width: 8),
          Text(
            "You're all caught up!",
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 35, height: 1, color: Colors.grey.shade300),
        ],
      ),
    );
  }
}
