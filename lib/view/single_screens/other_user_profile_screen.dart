import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/single_screens/single_post_page.dart';

class OtherUserProfileScreen extends StatefulWidget {
  final String userId;
  const OtherUserProfileScreen({super.key, required this.userId});

  @override
  State<OtherUserProfileScreen> createState() => _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen> {
  int selectedTab = 0;

  int friendCount = 0;
  Future<void> friendCountFunction() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    int c = await UserFirebaseServices().getFriendCount(
      currentUserId: currentUser!.uid,
    );
    setState(() {
      friendCount = c;
    });
  }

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

  // USER POSTS PAGINATION
  final ScrollController _scrollController = ScrollController();

  List<PostModel> posts = [];

  DocumentSnapshot<Map<String, dynamic>>? lastDocument;

  bool isLoading = false;
  bool hasMore = true;

  List<String> tabTitles = ["Posts", "Reels"];

  // GET USER DATA
  Future<void> userDataGet() async {
    try {
      UserModel? userD = await UserFirebaseServices().getUser(
        userId: widget.userId,
      );

      if (!mounted || userD == null) return;

      setState(() {
        userData = userD;
      });
    } catch (e) {
      print("Error getting user data: $e");
    }
  }

  // GET USER POSTS - PAGINATION
  Future<void> loadPosts() async {
    if (isLoading || !hasMore) return;

    setState(() {
      isLoading = true;
    });

    try {
      final result = await PostFirebaseServices().getPostsByUserId(
        widget.userId,
        lastDocument: lastDocument,
      );

      if (!mounted) return;
      setState(() {
        posts.addAll(result.posts);

        lastDocument = result.lastDocument;

        hasMore = result.hasMore;
      });
    } catch (e) {
      print("Error loading profile posts: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // SCROLL LISTENER - LOAD NEXT PAGE
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      loadPosts();
    }
  }

  @override
  void initState() {
    super.initState();

    userDataGet();
    friendCountFunction();
    loadPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                        "https://images.unsplash.com/photo-1623631484725-fef26b75b402?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fGNhbXB1c3xlbnwwfHwwfHx8MA%3D%3D",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    margin: EdgeInsets.only(top: 40, left: 10),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(child: Icon(Icons.arrow_back_ios, size: 20)),
                  ),
                ),

                Positioned(
                  bottom: -40,
                  left: 15,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(
                        userData.photoUrl.isEmpty
                            ? "https://www.bing.com/th/id/OIP.dDKYQqVBsG1tIt2uJzEJHwHaHa?w=193&h=193&c=8&rs=1&qlt=90&o=6&dpr=1.3&pid=ImgAns&rm=2"
                            : userData.photoUrl,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 50),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userData.name,
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    userData.bio.isEmpty ? "No data" : userData.bio,
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),

                  SizedBox(height: 10),

                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors.black54,
                      ),
                      SizedBox(width: 5),
                      Text(
                        "Homagama,Srilanka",
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  ),

                  SizedBox(height: 5),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 18,
                        color: Colors.black54,
                      ),
                      SizedBox(width: 5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "NSBM Green University,Srilanka",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            "Faculty of computing",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      profileStatItem(posts.length.toString(), "Posts"),
                      profileStatItem(friendCount.toString(), "Followers"),
                      profileStatItem(
                        userData.followingCount.toString(),
                        "Following",
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              "assets/icons/follow user.svg",
                              color: Colors.white,
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Follow",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              "assets/icons/message-circle.svg",
                              color: Colors.white,
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Message",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(tabTitles.length, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTab = index;
                          });
                        },
                        child: Column(
                          children: [
                            Text(
                              tabTitles[index],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: selectedTab == index
                                    ? AppColors.appLightGreenColor
                                    : Colors.black54,
                              ),
                            ),
                            SizedBox(height: 5),
                            Container(
                              width: 50,
                              height: 2,
                              color: selectedTab == index
                                  ? AppColors.appLightGreenColor
                                  : Colors.transparent,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: Colors.grey.shade300),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _buildTabContent(),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // BUILD TAB CONTENT
  Widget _buildTabContent() {
    if (selectedTab == 0) {
      // FIRST LOADING
      if (posts.isEmpty && isLoading) {
        return const Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      // NO POSTS
      if (posts.isEmpty) {
        return SizedBox(
          height: 200,
          child: Center(
            child: Text(
              "No posts yet",
              style: TextStyle(fontSize: 16, color: Colors.black38),
            ),
          ),
        );
      }

      return GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 5,
          mainAxisSpacing: 3,
        ),
        itemCount: posts.length + (isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          // LOADING INDICATOR AT GRID BOTTOM
          if (index == posts.length) {
            return const Center(child: CircularProgressIndicator());
          }

          final post = posts[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SinglePostPage(post: post),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                post.postImageUrl,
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
          );
        },
      );
    }

    return SizedBox(
      height: 200,
      child: Center(
        child: Text(
          "No ${tabTitles[selectedTab].toLowerCase()} yet",
          style: TextStyle(fontSize: 16, color: Colors.black38),
        ),
      ),
    );
  }
}

// PROFILE STAT ITEM
Widget profileStatItem(String count, String label) {
  return Column(
    children: [
      Text(count, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SizedBox(height: 3),
      Text(label, style: TextStyle(fontSize: 14, color: Colors.black54)),
    ],
  );
}
