import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/post_page.dart';

import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/view/chat_screen/chat_screen.dart';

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
  bool selected = false;

  // Firebase service
  final PostFirebaseServices _postServices = PostFirebaseServices();

  // Scroll controller
  final ScrollController _scrollController = ScrollController();

  // Post list
  List<PostModel> posts = [];

  // Pagination variables
  DocumentSnapshot<Map<String, dynamic>>? lastDocument;

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    // Load first 20 posts
    getPosts();

    // Listen to scroll
    _scrollController.addListener(_scrollListener);
  }

  // INITIAL POSTS + NEXT POSTS
  Future<void> getPosts() async {
    if (isLoadingMore || !hasMore) return;

    setState(() {
      if (posts.isEmpty) {
        isLoading = true;
      } else {
        isLoadingMore = true;
      }

      errorMessage = null;
    });

    try {
      PostPage postPage = await _postServices.getAllPosts(
        lastDocument: lastDocument,
      );

      if (!mounted) return;

      setState(() {
        // Add new posts without removing old posts
        posts.addAll(postPage.posts);

        // Update pagination cursor
        lastDocument = postPage.lastDocument;

        // Check more posts available
        hasMore = postPage.hasMore;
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
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      getPosts();
    }
  }

  // REFRESH POSTS
  Future<void> refreshPosts() async {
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
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refreshPosts,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Stack(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: width * 0.7,
                            height: height * 0.1,
                            child: Transform.translate(
                              offset: const Offset(-65, -15),
                              child: Image.asset(
                                "assets/images/uni connect text.png",
                                width: width * 0.8,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => NotificationsScreen(),
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.notifications_none_outlined,
                              size: 25,
                            ),
                          ),
                        ],
                      ),

                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 60),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SearchScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.only(left: 15),
                                width: width * 0.77,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(100),
                                  color: const Color(0xfff5f6f8),
                                ),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Icon(Icons.search, color: Colors.black38),
                                    SizedBox(width: 10),
                                    Text(
                                      "Search Profile",
                                      style: TextStyle(color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 20),

                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ChatScreen(),
                                  ),
                                );
                              },
                              child: AnimatedButton(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // INITIAL LOADING
                  if (isLoading && posts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xff2e9d59),
                        ),
                      ),
                    )
                  // ERROR MESSAGE
                  else if (errorMessage != null && posts.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Text(errorMessage!),
                          TextButton(
                            onPressed: getPosts,
                            child: const Text("Try Again"),
                          ),
                        ],
                      ),
                    )
                  else if (posts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text("No posts available"),
                      ),
                    )
                  else
                    Column(
                      children: [
                        ...posts.map((post) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      SinglePostPage(post: post),
                                ),
                              );
                            },
                            child: PostWidget(
                              postUserId: post.postAddUserId,
                              postId: post.id,
                              image: post.postImageUrl,
                              postCaption: post.postCaption,
                              postLike: post.postLikeCount,
                              userName: post.postAddUserName,
                              userImageUrl: post.postAddUserPhotoUrl,
                            ),
                          );
                        }),

                        if (isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xff2e9d59),
                              ),
                            ),
                          ),

                        // NEXT PAGE ERROR
                        if (errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.all(15),
                            child: TextButton(
                              onPressed: getPosts,
                              child: const Text("Load more posts"),
                            ),
                          ),

                        // NO MORE POSTS
                        if (!hasMore && posts.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              "You're all caught up!",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
