import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/view/single_screens/other_user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  final UserFirebaseServices _userServices = UserFirebaseServices();

  Timer? _debounce;

  List<UserModel> searchResults = [];

  bool isSearching = false;
  bool hasSearched = false;

  String? searchError;
  int _searchVersion = 0;

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _searchVersion++;

    final String searchText = value.trim();

    if (searchText.isEmpty) {
      setState(() {
        searchResults.clear();
        isSearching = false;
        hasSearched = false;
        searchError = null;
      });

      return;
    }

    setState(() {
      hasSearched = true;
      isSearching = true;
      searchError = null;
      searchResults.clear();
    });

    _debounce = Timer(const Duration(milliseconds: 350), () {
      searchUsers(searchText);
    });
  }

  // search user from firebase
  Future<void> searchUsers(String searchText) async {
    final String query = searchText.trim();

    if (query.isEmpty) return;

    _debounce?.cancel();

    final int currentVersion = ++_searchVersion;

    if (!mounted) return;

    setState(() {
      isSearching = true;
      hasSearched = true;
      searchError = null;
    });

    try {
      final List<UserModel> results = await _userServices.searchUsers(query);
      if (!mounted || currentVersion != _searchVersion) {
        return;
      }

      setState(() {
        searchResults = results;
        isSearching = false;
        searchError = null;
      });
    } catch (e) {
      if (!mounted || currentVersion != _searchVersion) {
        return;
      }

      setState(() {
        isSearching = false;
        searchResults.clear();
        searchError = 'Something went wrong. Please try again.';
      });

      debugPrint('Search error: $e');
    }
  }

  void clearSearch() {
    _debounce?.cancel();
    _searchVersion++;
    _searchController.clear();

    setState(() {
      searchResults.clear();
      isSearching = false;
      hasSearched = false;
      searchError = null;
    });
  }

  // search button action
  void onSearchButtonPressed() {
    _debounce?.cancel();

    final String searchText = _searchController.text.trim();

    if (searchText.isNotEmpty) {
      searchUsers(searchText);
    } else {
      clearSearch();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Search",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SEARCH TEXT FIELD
              SizedBox(
                width: double.infinity,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(fontSize: 14),

                        onChanged: onSearchChanged,

                        onSubmitted: (value) {
                          final query = value.trim();

                          if (query.isNotEmpty) {
                            searchUsers(query);
                          } else {
                            clearSearch();
                          }
                        },

                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xfff5f6f8),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(100),
                            borderSide: BorderSide.none,
                          ),

                          hintText: "Search Profile",

                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.black38,
                          ),

                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: clearSearch,
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.black45,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),

                    const SizedBox(width: 20),

                    InkWell(
                      onTap: onSearchButtonPressed,
                      borderRadius: BorderRadius.circular(15),

                      child: Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: AppColors.appLightGreenColor,
                        ),

                        child: const Center(
                          child: Icon(
                            Icons.search,
                            size: 25,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              if (hasSearched) ...[
                const Text(
                  "Search Results",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                if (isSearching)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: CircularProgressIndicator(color: Colors.green),
                    ),
                  )
                else if (searchError != null)
                  Center(
                    child: Column(
                      children: [
                        Text(searchError!),

                        TextButton(
                          onPressed: () {
                            searchUsers(_searchController.text.trim());
                          },
                          child: const Text("Try Again"),
                        ),
                      ],
                    ),
                  )
                else if (searchResults.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_search_outlined,
                            size: 55,
                            color: Colors.black38,
                          ),

                          SizedBox(height: 10),

                          Text(
                            "No users found",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            "Try searching with another name",
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Column(
                    children: searchResults.map((user) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  OtherUserProfileScreen(userId: user.userId),
                            ),
                          );
                        },
                        child: userCard(user),
                      );
                    }).toList(),
                  ),
              ]
              // DEFAULT SEARCH PAGE
              else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Recent",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      width: 100,
                      height: 40,
                      child: Center(
                        child: Text(
                          "See All  >",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "People You May Know",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      width: 100,
                      height: 40,
                      child: Center(
                        child: Text(
                          "See All  >",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Row(
                      children: [
                        friendCard(),
                        friendCard(),
                        friendCard(),
                        friendCard(),
                        friendCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget userCard(UserModel user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      width: double.infinity,

      child: Row(
        children: [
          // USER PROFILE IMAGE
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.grey.shade200,

            backgroundImage: user.photoUrl.isNotEmpty
                ? NetworkImage(user.photoUrl)
                : null,

            child: user.photoUrl.isEmpty
                ? const Icon(Icons.person, color: Colors.grey)
                : null,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  user.university,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            width: 100,
            height: 40,

            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),

              gradient: LinearGradient(
                colors: [Colors.green, Colors.lightGreenAccent],
              ),
            ),

            child: const Center(
              child: Text(
                "Follow",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget friendCard() {
  return Container(
    margin: const EdgeInsets.only(right: 15),
    width: 150,
    padding: const EdgeInsets.all(10),

    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: const [BoxShadow(blurRadius: 7, color: Colors.black26)],
      borderRadius: BorderRadius.circular(20),
    ),

    child: Column(
      children: [
        const CircleAvatar(
          radius: 30,
          backgroundImage: NetworkImage(
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSjDCTpWdyqoKbqcT5b5BEWca3Sd5X2QlGORRRjANrnfQ&s=10",
          ),
        ),

        const SizedBox(height: 8),

        const SizedBox(
          width: 100,
          child: Text(
            "Tharindu Nirmalcccccccccccccccccccccccccccc",
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),

        const SizedBox(height: 3),

        const Text(
          "Colombo University",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.black45,
          ),
        ),

        const SizedBox(height: 5),

        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: Colors.greenAccent.withOpacity(0.4),
          ),

          width: double.infinity,
          height: 25,

          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(Icons.person_add_alt), Text("   Friend")],
          ),
        ),
      ],
    ),
  );
}
