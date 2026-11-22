import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/chat_service.dart';
import 'package:uniconnect_platform/view/message/conversation_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final ChatFirebaseServices _chat = ChatFirebaseServices.instance;

  String searchQuery = '';

  static const Color primary = Color(0xFF087F5B);
  static const Color background = Color(0xFFF5F8F6);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openChat(UserModel friend) async {
    try {
      final chatId = await _chat.createOrGetChat(friend);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationScreen(chatId: chatId, friend: friend),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please login to use chat.')),
      );
    }

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearch(),
            Expanded(
              child: StreamBuilder<List<UserModel>>(
                stream: _chat.followingUsersStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _empty(
                      Icons.error_outline_rounded,
                      'Something went wrong',
                      'Please try again.',
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: primary),
                    );
                  }

                  final users = snapshot.data!.where((user) {
                    return user.name.toLowerCase().contains(searchQuery) ||
                        user.university.toLowerCase().contains(searchQuery);
                  }).toList();

                  if (users.isEmpty) {
                    return _empty(
                      Icons.people_outline_rounded,
                      searchQuery.isEmpty
                          ? 'No following users yet'
                          : 'No users found',
                      searchQuery.isEmpty
                          ? 'Follow people to start conversations with them.'
                          : 'Try another name.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
                    itemCount: users.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 11),
                    itemBuilder: (context, index) {
                      return _friendTile(users[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Messages',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    color: Color(0xFF172C23),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Connect with people you follow',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.forum_rounded, color: primary, size: 23),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 53,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EFEB)),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: Colors.grey.shade500),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => searchQuery = value.trim().toLowerCase());
              },
              decoration: const InputDecoration(
                hintText: 'Search people...',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() => searchQuery = '');
              },
              child: const Icon(Icons.close_rounded, size: 19),
            ),
        ],
      ),
    );
  }

  Widget _friendTile(UserModel friend) {
    final chatId = _chat.chatIdFor(
      FirebaseAuth.instance.currentUser!.uid,
      friend.userId,
    );

    return StreamBuilder<bool>(
      stream: _chat.blockedStatusStream(friend.userId),
      builder: (context, blockSnapshot) {
        final blocked = blockSnapshot.data ?? false;

        return StreamBuilder(
          stream: _chat.chatStream(chatId),
          builder: (context, chatSnapshot) {
            final data = chatSnapshot.data?.data();

            final lastMessage = data?['lastMessage']?.toString() ?? '';

            final lastSender = data?['lastSenderId']?.toString() ?? '';

            final unread =
                (data?['unreadCounts'] as Map<String, dynamic>?)?[FirebaseAuth
                    .instance
                    .currentUser!
                    .uid] ??
                0;

            final time = data?['lastMessageTime'];

            return GestureDetector(
              onTap: blocked ? null : () => _openChat(friend),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEDF1EE)),
                ),
                child: Row(
                  children: [
                    _avatar(friend),
                    const SizedBox(width: 13),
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
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1D3027),
                                  ),
                                ),
                              ),
                              if (time is DateTime || time != null)
                                Text(
                                  _formatTime(time),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  blocked
                                      ? 'Conversation unavailable'
                                      : lastMessage.isEmpty
                                      ? friend.university.isEmpty
                                            ? 'Start a conversation'
                                            : friend.university
                                      : '${lastSender == FirebaseAuth.instance.currentUser!.uid ? 'You: ' : ''}$lastMessage',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                              if (!blocked && (unread as num) > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    unread.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      blocked
                          ? Icons.block_rounded
                          : Icons.chevron_right_rounded,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _avatar(UserModel user) {
    return CircleAvatar(
      radius: 27,
      backgroundColor: const Color(0xFFE2F2E9),
      backgroundImage: user.photoUrl.isNotEmpty
          ? NetworkImage(user.photoUrl)
          : null,
      child: user.photoUrl.isEmpty
          ? const Icon(Icons.person_rounded, color: primary, size: 27)
          : null,
    );
  }

  String _formatTime(dynamic value) {
    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else if (value != null && value is dynamic) {
      try {
        date = value.toDate() as DateTime;
      } catch (_) {}
    }

    if (date == null) return '';

    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _empty(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 85,
              width: 85,
              decoration: const BoxDecoration(
                color: Color(0xFFE5F2EA),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: primary),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
