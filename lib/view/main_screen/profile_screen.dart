import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/view/settings/settings_screen.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/main_screen/edit_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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

  // USER POSTS PAGINATION
  final ScrollController _scrollController = ScrollController();

  List<PostModel> posts = [];

  DocumentSnapshot<Map<String, dynamic>>? lastDocument;

  bool isLoading = false;
  bool hasMore = true;

  List<String> tabTitles = ["Posts", "Reels", "Media", "saved"];

  // GET USER DATA
  Future<void> userDataGet() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    try {
      UserModel? userD = await UserFirebaseServices().getUser(
        userId: currentUser.uid,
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

    // LOAD FIRST 20 POSTS
    loadPosts();

    // LISTEN TO SCROLL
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
                        currentUser.isAnonymous
                            ? "https://th.bing.com/th/id/OIP.kUBnA1VrEWVcLTKA51HlkwHaHa?w=199&h=199&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3"
                            : "https://images.unsplash.com/photo-1623631484725-fef26b75b402?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fGNhbXB1c3xlbnwwfHwwfHx8MA%3D%3D",
                      ),
                      fit: currentUser.isAnonymous
                          ? BoxFit.contain
                          : BoxFit.cover,
                    ),
                  ),
                ),

                Positioned(
                  bottom: -40,
                  left: 15,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: currentUser.isAnonymous
                          ? Border.all(color: Colors.black, width: 2)
                          : Border.all(color: Colors.white, width: 3),
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(
                        currentUser.isAnonymous
                            ? "https://th.bing.com/th/id/OIP.vmoycMUOmbcs0Vw-1iIdVAHaHa?w=176&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3"
                            : userData.photoUrl.isEmpty
                            ? "https://images.unsplash.com/photo-1513258496099-48168024aec0?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTh8fHN0dWRlbnR8ZW58MHx8MHx8fDA%3D"
                            : userData.photoUrl,
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 50,
                  right: 10,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SettingsScreen(userData: userData),
                        ),
                      );
                    },
                    child: Container(
                      width: 70,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(blurRadius: 10, color: Colors.black),
                        ],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(child: Icon(Icons.settings)),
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
                    currentUser.isAnonymous ? "Anonymous User" : userData.name,
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Passionate about coding",
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),

                  Text(
                    "Eat 🍔 Sleep 😴 Coding 👨‍💻 repeat 📧",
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
                      profileStatItem(
                        currentUser.isAnonymous
                            ? "0"
                            : userData.postCount.toString(),
                        "Posts",
                      ),
                      profileStatItem(
                        currentUser.isAnonymous ? "0" : friendCount.toString(),
                        "Followers",
                      ),
                      profileStatItem(
                        currentUser.isAnonymous
                            ? "0"
                            : userData.followingCount.toString(),
                        "Following",
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfile(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColors.appDarkGreenColor,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      child: Text(
                        "Edit Profile",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.appDarkGreenColor,
                        ),
                      ),
                    ),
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

          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: post.postImageUrl.isNotEmpty
                ? Image.network(
                    post.postImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey,
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey.shade200,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.grey,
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
