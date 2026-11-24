import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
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
  List<UserModel> suggestions = [];
  List<RecentSearchUser> recentUsers = [];

  bool isSearching = false;
  bool hasSearched = false;
  bool isLoadingSuggestions = true;

  String? searchError;
  int _searchVersion = 0;

  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  static const String _recentStorageKey = 'uniconnect_recent_searches';

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _loadSuggestions();
  }

  // RECENT SEARCHES
  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList(_recentStorageKey) ?? [];

    final loaded = <RecentSearchUser>[];

    for (final item in savedList) {
      try {
        loaded.add(
          RecentSearchUser.fromJson(
            Map<String, dynamic>.from(jsonDecode(item)),
          ),
        );
      } catch (_) {}
    }

    if (!mounted) return;

    setState(() {
      recentUsers = loaded;
    });
  }

  Future<void> _saveRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();

    final savedList = recentUsers
        .map((user) => jsonEncode(user.toJson()))
        .toList();

    await prefs.setStringList(_recentStorageKey, savedList);
  }

  Future<void> _addRecentUser(UserModel user) async {
    if (user.userId.isEmpty || user.userId == currentUserId) return;

    final recent = RecentSearchUser(
      userId: user.userId,
      name: user.name,
      photoUrl: user.photoUrl,
      university: user.university,
    );

    setState(() {
      recentUsers.removeWhere((item) => item.userId == user.userId);
      recentUsers.insert(0, recent);
      if (recentUsers.length > 15) {
        recentUsers = recentUsers.take(15).toList();
      }
    });

    await _saveRecentSearches();
  }

  Future<void> _removeRecentUser(String userId) async {
    setState(() {
      recentUsers.removeWhere((user) => user.userId == userId);
    });

    await _saveRecentSearches();
  }

  Future<void> _clearAllRecent() async {
    setState(() {
      recentUsers.clear();
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentStorageKey);
  }

  //PEOPLE YOU MAY KNOW

  Future<void> _loadSuggestions() async {
    if (currentUserId.isEmpty) {
      setState(() => isLoadingSuggestions = false);
      return;
    }

    setState(() => isLoadingSuggestions = true);

    try {
      final users = await _userServices.getSuggestedUsers(
        currentUserId: currentUserId,
      );

      if (!mounted) return;

      setState(() {
        suggestions = users;
        isLoadingSuggestions = false;
      });
    } catch (e) {
      debugPrint('Suggestion error: $e');

      if (!mounted) return;

      setState(() {
        suggestions = [];
        isLoadingSuggestions = false;
      });
    }
  }

  //SEARCH

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _searchVersion++;

    final query = value.trim();

    if (query.isEmpty) {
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
      searchUsers(query);
    });
  }

  Future<void> searchUsers(String searchText) async {
    final query = searchText.trim();
    if (query.isEmpty) return;

    _debounce?.cancel();

    final currentVersion = ++_searchVersion;

    if (!mounted) return;

    setState(() {
      isSearching = true;
      hasSearched = true;
      searchError = null;
    });

    try {
      final results = await _userServices.searchUsers(query);

      if (!mounted || currentVersion != _searchVersion) return;

      final filtered = results
          .where((user) => user.userId != currentUserId)
          .toList();

      setState(() {
        searchResults = filtered;
        isSearching = false;
        searchError = null;
      });
    } catch (e) {
      if (!mounted || currentVersion != _searchVersion) return;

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

  void onSearchButtonPressed() {
    _debounce?.cancel();

    final query = _searchController.text.trim();

    if (query.isNotEmpty) {
      searchUsers(query);
    } else {
      clearSearch();
    }
  }

  //PROFILE NAVIGATION

  Future<void> _openUserProfile(
    String userId, {
    UserModel? user,
    RecentSearchUser? recent,
  }) async {
    if (user != null) {
      await _addRecentUser(user);
    } else if (recent != null) {
      final recentUser = UserModel(
        userId: recent.userId,
        name: recent.name,
        university: recent.university,
        photoUrl: recent.photoUrl,
        bio: '',
        followersCount: 0,
        followingCount: 0,
        postCount: 0,
        savedPost: [],
        backgroundImageUrl: '',
        userEmail: '',
        savedJobs: [],
        userFriends: [],
        followers: [],
        following: [],
        isUserVerified: false,
        accountCreateDate: DateTime.now(),
      );

      await _addRecentUser(recentUser);
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OtherUserProfileScreen(userId: userId)),
    );
  }

  //UI

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final background = theme.scaffoldBackgroundColor;
    final cardColor = isDark ? const Color(0xFF20252B) : Colors.white;
    final textColor = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Discover',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchField(isDark),

              const SizedBox(height: 25),

              if (hasSearched) ...[
                _sectionTitle(
                  'Search Results',
                  subtitle: '${searchResults.length} users found',
                ),
                const SizedBox(height: 14),
                _buildSearchResults(cardColor, textColor),
              ] else ...[
                if (recentUsers.isNotEmpty) ...[
                  _buildRecentSection(cardColor, textColor),
                  const SizedBox(height: 28),
                ],

                _buildSuggestionsSection(cardColor, textColor),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- SEARCH FIELD ----------------

  Widget _buildSearchField(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF22282E) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0 : 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        autofocus: false,
        onChanged: onSearchChanged,
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) {
            searchUsers(value);
          } else {
            clearSearch();
          }
        },
        decoration: InputDecoration(
          hintText: 'Search people, names...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.green.shade600),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: clearSearch,
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  // ---------------- SEARCH RESULTS ----------------

  Widget _buildSearchResults(Color cardColor, Color textColor) {
    if (isSearching) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 45),
          child: CircularProgressIndicator(color: Colors.green),
        ),
      );
    }

    if (searchError != null) {
      return _emptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Something went wrong',
        subtitle: searchError!,
        action: TextButton(
          onPressed: () => searchUsers(_searchController.text),
          child: const Text('Try again'),
        ),
      );
    }

    if (searchResults.isEmpty) {
      return _emptyState(
        icon: Icons.person_search_rounded,
        title: 'No people found',
        subtitle: 'Try searching with another name.',
      );
    }

    return Column(
      children: searchResults.map((user) {
        return _searchResultTile(user, cardColor, textColor);
      }).toList(),
    );
  }

  Widget _searchResultTile(UserModel user, Color cardColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          _avatar(user.photoUrl, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => _openUserProfile(user.userId, user: user),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.university.isNotEmpty
                        ? user.university
                        : 'UniConnect member',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _followButton(user.userId),
        ],
      ),
    );
  }

  // ---------------- RECENT ----------------

  Widget _buildRecentSection(Color cardColor, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Recent',
          trailing: GestureDetector(
            onTap: _clearAllRecent,
            child: Text(
              'Clear all',
              style: TextStyle(
                color: Colors.green.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        ...recentUsers.map((recent) {
          return Container(
            margin: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                _avatar(recent.photoUrl, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        _openUserProfile(recent.userId, recent: recent),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recent.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (recent.university.isNotEmpty)
                          Text(
                            recent.university,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeRecentUser(recent.userId),
                  tooltip: 'Remove from recent',
                  icon: Icon(
                    Icons.close_rounded,
                    color: Colors.grey.shade500,
                    size: 20,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ---------------- SUGGESTIONS ----------------

  Widget _buildSuggestionsSection(Color cardColor, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'People You May Know',
          subtitle: 'Discover students in UniConnect',
        ),
        const SizedBox(height: 15),

        if (isLoadingSuggestions)
          const SizedBox(
            height: 210,
            child: Center(
              child: CircularProgressIndicator(color: Colors.green),
            ),
          )
        else if (suggestions.isEmpty)
          _emptyState(
            icon: Icons.people_outline_rounded,
            title: 'No suggestions yet',
            subtitle: 'Check back later to discover new people.',
          )
        else
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: suggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return _suggestionCard(
                  suggestions[index],
                  cardColor,
                  textColor,
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _suggestionCard(UserModel user, Color cardColor, Color textColor) {
    return Container(
      width: 175,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => _openUserProfile(user.userId, user: user),
            child: _avatar(user.photoUrl, size: 72),
          ),
          const SizedBox(height: 12),

          Text(
            user.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),

          Text(
            user.university.isNotEmpty ? user.university : 'UniConnect student',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const Spacer(),

          SizedBox(width: double.infinity, child: _followButton(user.userId)),
        ],
      ),
    );
  }

  // ---------------- FOLLOW BUTTON ----------------

  Widget _followButton(String targetUserId) {
    if (currentUserId.isEmpty || targetUserId == currentUserId) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<bool>(
      stream: _userServices.isFollowingStream(currentUserId, targetUserId),
      builder: (context, snapshot) {
        final isFollowing = snapshot.data ?? false;

        return SizedBox(
          height: 37,
          child: ElevatedButton(
            onPressed: snapshot.connectionState == ConnectionState.waiting
                ? null
                : () async {
                    try {
                      await _userServices.toggleFollow(
                        currentUserId,
                        targetUserId,
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not update follow status.'),
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: isFollowing
                  ? Colors.grey.shade200
                  : Colors.green.shade600,
              foregroundColor: isFollowing
                  ? Colors.grey.shade800
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isFollowing ? 'Following' : 'Follow',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        );
      },
    );
  }

  // ---------------- HELPERS ----------------

  Widget _sectionTitle(String title, {String? subtitle, Widget? trailing}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _avatar(String photoUrl, {required double size}) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: photoUrl.trim().isNotEmpty
          ? NetworkImage(photoUrl)
          : null,
      child: photoUrl.trim().isEmpty
          ? Icon(Icons.person_rounded, color: Colors.grey.shade500)
          : null,
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? action,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          if (action != null) action,
        ],
      ),
    );
  }
}

// ---------------- RECENT SEARCH MODEL ----------------

class RecentSearchUser {
  final String userId;
  final String name;
  final String photoUrl;
  final String university;

  RecentSearchUser({
    required this.userId,
    required this.name,
    required this.photoUrl,
    required this.university,
  });

  factory RecentSearchUser.fromJson(Map<String, dynamic> json) {
    return RecentSearchUser(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      university: json['university'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'photoUrl': photoUrl,
    'university': university,
  };
}
