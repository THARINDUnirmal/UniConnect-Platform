import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/chat_service.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/view/message/conversation_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatFirebaseServices chatService = ChatFirebaseServices.instance;

  final TextEditingController searchController = TextEditingController();

  final Color primaryGreen = const Color(0xFF176B50);
  final Color backgroundColor = const Color(0xFFF5F8F6);

  String searchQuery = '';

  // Users whose follow prompt has been dismissed.
  // They can then open/read the incoming conversation without following.
  final Set<String> _dismissedFollowPrompts = {};

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // GET CHAT PARTNER ID
  String? _getPartnerId(Map<String, dynamic> chatData, String myId) {
    final members = List<String>.from(chatData['members'] ?? []);

    for (final id in members) {
      if (id != myId) return id;
    }

    return null;
  }

  // GET LAST MESSAGE TIME
  DateTime _getChatTime(Map<String, dynamic> data) {
    final time = data['lastMessageTime'];

    if (time is Timestamp) {
      return time.toDate();
    }

    if (time is DateTime) {
      return time;
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  // TIME FORMAT
  String _formatTime(DateTime time) {
    final now = DateTime.now();

    final sameDay =
        now.year == time.year && now.month == time.month && now.day == time.day;

    if (sameDay) {
      final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = time.hour >= 12 ? 'PM' : 'AM';

      return "$hour:$minute $period";
    }

    if (now.difference(time).inDays < 7) {
      const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

      return days[time.weekday - 1];
    }

    return "${time.day}/${time.month}/${time.year}";
  }

  // OPEN EXISTING CHAT
  void _openConversation(String chatId, UserModel friend) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversationScreen(chatId: chatId, friend: friend),
      ),
    );
  }

  // FOLLOW AND OPEN CHAT
  Future<void> _followAndOpenChat(UserModel friend, String chatId) async {
    final me = FirebaseAuth.instance.currentUser;

    if (me == null) return;

    try {
      await UserFirebaseServices().toggleFollow(me.uid, friend.userId);

      if (!mounted) return;

      Navigator.pop(context); // Close dialog

      _openConversation(chatId, friend);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Follow failed: $e')));
    }
  }

  // FOLLOW PROMPT
  Future<void> _showFollowPrompt(UserModel friend, String chatId) async {
    if (_dismissedFollowPrompts.contains(friend.userId)) {
      _openConversation(chatId, friend);
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5EE),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 30,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Follow this user?',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF202A25),
                  ),
                ),

                const SizedBox(height: 9),

                Text(
                  'You received a message from ${friend.name}. '
                  'Follow this user to connect with them on UniConnect.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 22),

                // FOLLOW BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      final me = FirebaseAuth.instance.currentUser;

                      if (me == null) return;

                      try {
                        await UserFirebaseServices().toggleFollow(
                          me.uid,
                          friend.userId,
                        );

                        if (!mounted) return;

                        Navigator.pop(dialogContext);

                        _openConversation(chatId, friend);
                      } catch (e) {
                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not follow user: $e')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Follow',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // CLOSE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () {
                      _dismissedFollowPrompts.add(friend.userId);
                      Navigator.pop(dialogContext);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      side: BorderSide(color: Colors.grey.shade200),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // HANDLE ROW TAP
  Future<void> _handleChatTap({
    required String chatId,
    required UserModel friend,
    required bool isFollowing,
  }) async {
    if (isFollowing) {
      _openConversation(chatId, friend);
      return;
    }

    await _showFollowPrompt(friend, chatId);
  }

  // START CHAT FOR A FOLLOWED USER WITHOUT AN EXISTING CHAT
  Future<void> _startNewChat(UserModel friend) async {
    try {
      final chatId = await chatService.createOrGetChat(friend);

      if (!mounted) return;

      _openConversation(chatId, friend);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // SEARCH
  bool _matchesSearch(String name, String university) {
    if (searchQuery.trim().isEmpty) return true;

    final query = searchQuery.toLowerCase().trim();

    return name.toLowerCase().contains(query) ||
        university.toLowerCase().contains(query);
  }

  // CHAT ROW
  Widget _buildChatRow({
    required UserModel friend,
    required String? chatId,
    required Map<String, dynamic>? chatData,
    required bool isFollowing,
  }) {
    final me = FirebaseAuth.instance.currentUser?.uid ?? '';

    final unreadCounts = Map<String, dynamic>.from(
      chatData?['unreadCounts'] ?? {},
    );

    final unreadCount = (unreadCounts[me] as num?)?.toInt() ?? 0;

    final lastMessage = (chatData?['lastMessage'] ?? '').toString().trim();

    final lastSenderId = (chatData?['lastSenderId'] ?? '').toString();

    final hasChat = chatId != null && chatData != null;

    String subtitle;

    if (!hasChat) {
      subtitle = friend.university.isNotEmpty
          ? friend.university
          : 'Tap to start a conversation';
    } else if (lastMessage.isEmpty) {
      subtitle = 'Start a conversation';
    } else if (lastSenderId == me) {
      subtitle = 'You: $lastMessage';
    } else {
      subtitle = lastMessage;
    }

    final time = hasChat ? _getChatTime(chatData) : null;

    if (!_matchesSearch(friend.name, friend.university)) {
      return const SizedBox.shrink();
    }

    return InkWell(
      onTap: () {
        if (hasChat) {
          _handleChatTap(
            chatId: chatId,
            friend: friend,
            isFollowing: isFollowing,
          );
        } else {
          _startNewChat(friend);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            // PROFILE PHOTO
            CircleAvatar(
              radius: 27,
              backgroundColor: const Color(0xFFE5F1E8),
              backgroundImage: friend.photoUrl.isNotEmpty
                  ? NetworkImage(friend.photoUrl)
                  : null,
              child: friend.photoUrl.isEmpty
                  ? Icon(Icons.person_rounded, color: primaryGreen, size: 27)
                  : null,
            ),

            const SizedBox(width: 12),

            // NAME + MESSAGE
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          friend.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF202A25),
                          ),
                        ),
                      ),
                      if (time != null)
                        Text(
                          _formatTime(time),
                          style: TextStyle(
                            fontSize: 11,
                            color: unreadCount > 0
                                ? primaryGreen
                                : Colors.grey.shade500,
                            fontWeight: unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: unreadCount > 0
                                ? const Color(0xFF303B34)
                                : Colors.grey.shade600,
                            fontWeight: unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),

                      if (unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FOLLOWING USERS WITHOUT CHATS
  Widget _buildFollowingOnlyUsers({
    required List<UserModel> following,
    required Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>
    chatsByUser,
    required Set<String> hiddenChatIds,
  }) {
    final myId = FirebaseAuth.instance.currentUser?.uid ?? '';

    final usersWithoutChat = following.where((user) {
      final chat = chatsByUser[user.userId];

      if (chat == null) return true;

      return hiddenChatIds.contains(chat.id);
    }).toList();

    return Column(
      children: usersWithoutChat.map((friend) {
        final chat = chatsByUser[friend.userId];

        // If the chat exists but is hidden, it behaves like a new chat row.
        return _buildChatRow(
          friend: friend,
          chatId: chat != null && hiddenChatIds.contains(chat.id)
              ? null
              : chat?.id,
          chatData: chat != null && !hiddenChatIds.contains(chat.id)
              ? chat.data()
              : null,
          isFollowing: true,
        );
      }).toList(),
    );
  }

  // BUILD EXISTING CHATS
  Widget _buildExistingChats({
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> chatDocs,
    required List<UserModel> following,
    required Set<String> hiddenChatIds,
  }) {
    final myId = FirebaseAuth.instance.currentUser?.uid ?? '';

    final followingById = {for (final user in following) user.userId: user};

    // Sort chats by most recent message first.
    final visibleChats = chatDocs.where((doc) {
      return !hiddenChatIds.contains(doc.id);
    }).toList();

    visibleChats.sort((a, b) {
      final timeA = _getChatTime(a.data());
      final timeB = _getChatTime(b.data());
      return timeB.compareTo(timeA);
    });

    return Column(
      children: visibleChats.map((chatDoc) {
        final chatData = chatDoc.data();
        final partnerId = _getPartnerId(chatData, myId);

        if (partnerId == null) return const SizedBox.shrink();

        final isFollowing = followingById.containsKey(partnerId);

        // If the user is already in the following list, use cached user data.
        final existingUser = followingById[partnerId];

        if (existingUser != null) {
          return _buildChatRow(
            friend: existingUser,
            chatId: chatDoc.id,
            chatData: chatData,
            isFollowing: true,
          );
        }

        // Incoming message from someone the current user does not follow.
        return FutureBuilder<UserModel?>(
          future: chatService.getUserById(partnerId),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data == null) {
              if (snapshot.hasError) {
                return const SizedBox.shrink();
              }

              return const SizedBox.shrink();
            }

            final friend = snapshot.data!;

            return _buildChatRow(
              friend: friend,
              chatId: chatDoc.id,
              chatData: chatData,
              isFollowing: isFollowing,
            );
          },
        );
      }).toList(),
    );
  }

  // MERGE FOLLOWING + CHATS
  Widget _buildMergedList({
    required List<UserModel> following,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> chatDocs,
    required Set<String> hiddenChatIds,
  }) {
    final myId = FirebaseAuth.instance.currentUser?.uid ?? '';

    // Map chat documents by other user ID.
    final chatsByUser = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};

    for (final chatDoc in chatDocs) {
      final partnerId = _getPartnerId(chatDoc.data(), myId);

      if (partnerId != null) {
        chatsByUser[partnerId] = chatDoc;
      }
    }

    final visibleChatDocs = chatDocs.where((doc) {
      return !hiddenChatIds.contains(doc.id);
    }).toList();

    final followedUsersWithChats = <String>{};

    for (final doc in visibleChatDocs) {
      final partnerId = _getPartnerId(doc.data(), myId);

      if (partnerId != null) {
        followedUsersWithChats.add(partnerId);
      }
    }

    // Followed users who don't have an existing visible chat.
    final newFollowing = following.where((user) {
      return !followedUsersWithChats.contains(user.userId);
    }).toList();

    final visibleFollowingChats = following.where((user) {
      return followedUsersWithChats.contains(user.userId);
    }).toList();

    // Build list: chats first, then followed users without a conversation.
    return Column(
      children: [
        _buildExistingChats(
          chatDocs: visibleChatDocs,
          following: following,
          hiddenChatIds: hiddenChatIds,
        ),

        if (newFollowing.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildFollowingOnlyUsers(
            following: newFollowing,
            chatsByUser: chatsByUser,
            hiddenChatIds: hiddenChatIds,
          ),
        ],
      ],
    );
  }

  // EMPTY SEARCH / CHAT STATE
  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 70),
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3EC),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: primaryGreen,
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No conversations yet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Follow users or wait for someone to message you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser?.uid;

    if (myId == null) {
      return const Scaffold(
        body: Center(child: Text('Please login to view chats.')),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Chats',
          style: TextStyle(
            color: primaryGreen,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 15),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F3F1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade600,
                  ),
                  hintText: 'Search people or chats...',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade500,
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          // REAL-TIME MERGED CHAT LIST
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: chatService.followingUsersStream(),
              builder: (context, followingSnapshot) {
                if (followingSnapshot.hasError) {
                  return Center(
                    child: Text('Error: ${followingSnapshot.error}'),
                  );
                }

                if (!followingSnapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  );
                }

                final following = followingSnapshot.data!;

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: chatService.allChatsStream(),
                  builder: (context, chatsSnapshot) {
                    if (chatsSnapshot.hasError) {
                      return Center(
                        child: Text('Error: ${chatsSnapshot.error}'),
                      );
                    }

                    if (!chatsSnapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(color: primaryGreen),
                      );
                    }

                    final chats = chatsSnapshot.data!.docs;

                    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(myId)
                          .collection('hiddenChats')
                          .snapshots(),
                      builder: (context, hiddenSnapshot) {
                        if (hiddenSnapshot.hasError) {
                          return Center(
                            child: Text('Error: ${hiddenSnapshot.error}'),
                          );
                        }

                        if (!hiddenSnapshot.hasData) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: primaryGreen,
                            ),
                          );
                        }

                        final hiddenChatIds = hiddenSnapshot.data!.docs
                            .map((doc) => doc.id)
                            .toSet();

                        final hasAny =
                            chats.any(
                              (doc) => !hiddenChatIds.contains(doc.id),
                            ) ||
                            following.isNotEmpty;

                        if (!hasAny && searchQuery.isEmpty) {
                          return _emptyState();
                        }

                        return ListView(
                          padding: const EdgeInsets.only(bottom: 20),
                          children: [
                            _buildMergedList(
                              following: following,
                              chatDocs: chats,
                              hiddenChatIds: hiddenChatIds,
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
