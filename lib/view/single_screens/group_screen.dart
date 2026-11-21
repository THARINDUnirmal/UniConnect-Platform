import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/services/firebase/firestore/chat_service.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  bool isGroupMode = false;
  String searchQuery = '';

  final Color primary = const Color(0xFF6C63FF);
  final Color background = const Color(0xFFF6F7FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildToggle(),
            _buildSearch(),
            Expanded(
              child: isGroupMode ? _buildGroupChats() : _buildSingleChats(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: isGroupMode ? _createGroup : _startSingleChat,
        backgroundColor: primary,
        elevation: 4,
        child: Icon(
          isGroupMode ? Icons.group_add_rounded : Icons.add_comment_rounded,
          color: Colors.white,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Messages',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF20233A),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isGroupMode
                      ? 'Connect with your groups'
                      : 'Connect with your friends',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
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
            child: Icon(Icons.forum_rounded, color: primary, size: 23),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // CHAT / GROUP TOGGLE
  // ---------------------------------------------------------

  Widget _buildToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEAF4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _toggleButton('Chats', false),
          _toggleButton('Groups', true),
        ],
      ),
    );
  }

  Widget _toggleButton(String title, bool group) {
    final selected = isGroupMode == group;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => isGroupMode = group),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(.04),
                      blurRadius: 8,
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: selected ? primary : Colors.grey.shade600,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // SEARCH
  // ---------------------------------------------------------

  Widget _buildSearch() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: Colors.grey.shade500),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: (value) =>
                  setState(() => searchQuery = value.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search conversations...',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // SINGLE CHAT INBOX
  // ---------------------------------------------------------

  Widget _buildSingleChats() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ChatService.instance.getSingleChats(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _errorWidget();
        }

        if (!snapshot.hasData) {
          return _loading();
        }

        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data();
          final name = (data['friendName'] ?? data['friendId'] ?? '')
              .toString()
              .toLowerCase();
          return name.contains(searchQuery) ||
              (data['lastMessage'] ?? '').toString().toLowerCase().contains(
                searchQuery,
              );
        }).toList();

        if (docs.isEmpty) {
          return _emptyWidget(
            Icons.chat_bubble_outline_rounded,
            'No chats yet',
            'Start a conversation with a friend.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data();
            return _chatTile(data, false);
          },
        );
      },
    );
  }

  // ---------------------------------------------------------
  // GROUP CHAT INBOX
  // ---------------------------------------------------------

  Widget _buildGroupChats() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ChatService.instance.getGroupChats(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return _errorWidget();
        if (!snapshot.hasData) return _loading();

        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data();
          return (data['groupName'] ?? '').toString().toLowerCase().contains(
                searchQuery,
              ) ||
              (data['lastMessage'] ?? '').toString().toLowerCase().contains(
                searchQuery,
              );
        }).toList();

        if (docs.isEmpty) {
          return _emptyWidget(
            Icons.groups_2_outlined,
            'No groups yet',
            'Create a group and start sharing.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            return _chatTile(docs[index].data(), true);
          },
        );
      },
    );
  }

  // ---------------------------------------------------------
  // CHAT TILE
  // ---------------------------------------------------------

  Widget _chatTile(Map<String, dynamic> data, bool group) {
    final chatId = data['chatId']?.toString() ?? '';
    final name = group
        ? (data['groupName'] ?? 'New Group').toString()
        : (data['friendName'] ?? 'Friend').toString();

    final lastMessage = (data['lastMessage'] ?? 'Start chatting').toString();

    final unread = (data['unreadCount'] ?? 0) as num;

    return GestureDetector(
      onTap: () {
        ChatService.instance.markChatRead(chatId: chatId, isGroup: group);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConversationScreen(
              chatId: chatId,
              chatName: name,
              isGroup: group,
              members: List<String>.from(data['members'] ?? []),
            ),
          ),
        );
      },
      onLongPress: () => _deleteChat(chatId, group),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            _avatar(name, group),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF25263B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (unread > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  unread.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // AVATAR
  // ---------------------------------------------------------

  Widget _avatar(String name, bool group) {
    return Container(
      height: 54,
      width: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: group
              ? const [Color(0xFF00BFA6), Color(0xFF00A1C9)]
              : const [Color(0xFF8A7CFF), Color(0xFF6657E8)],
        ),
      ),
      child: Center(
        child: Icon(
          group ? Icons.groups_rounded : Icons.person_rounded,
          color: Colors.white,
          size: 25,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // START PRIVATE CHAT
  // ---------------------------------------------------------

  Future<void> _startSingleChat() async {
    final controller = TextEditingController();

    final friendId = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start a conversation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter friend Firebase UID',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Chat'),
          ),
        ],
      ),
    );

    if (friendId == null || friendId.isEmpty || !mounted) return;

    try {
      final chatId = await ChatService.instance.createSingleChat(friendId);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationScreen(
            chatId: chatId,
            chatName: 'Friend',
            isGroup: false,
            members: [FirebaseAuth.instance.currentUser!.uid, friendId],
          ),
        ),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  // ---------------------------------------------------------
  // CREATE GROUP
  // ---------------------------------------------------------

  Future<void> _createGroup() async {
    final nameController = TextEditingController();
    final membersController = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create a group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Group name',
                hintText: 'Example: Flutter Developers',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: membersController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Member UIDs',
                hintText: 'Paste member UIDs separated by commas',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, {
              'name': nameController.text.trim(),
              'members': membersController.text.trim(),
            }),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (result == null || !mounted) return;

    final name = result['name'] ?? '';
    final members = (result['members'] ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (name.isEmpty) {
      _showError('Enter a group name');
      return;
    }

    try {
      final groupId = await ChatService.instance.createGroupChat(
        groupName: name,
        memberIds: members,
      );

      if (!mounted) return;

      final currentUser = FirebaseAuth.instance.currentUser!.uid;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationScreen(
            chatId: groupId,
            chatName: name,
            isGroup: true,
            members: [currentUser, ...members],
          ),
        ),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  // ---------------------------------------------------------
  // DELETE CHAT
  // ---------------------------------------------------------

  Future<void> _deleteChat(String chatId, bool group) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete conversation?'),
        content: const Text(
          'This conversation will be removed from your inbox.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ChatService.instance.deleteChat(chatId: chatId, isGroup: group);
    } catch (e) {
      _showError(e.toString());
    }
  }

  // ---------------------------------------------------------
  // STATES
  // ---------------------------------------------------------

  Widget _loading() {
    return Center(child: CircularProgressIndicator(color: primary));
  }

  Widget _errorWidget() {
    return const Center(child: Text('Something went wrong'));
  }

  Widget _emptyWidget(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 65, color: const Color(0xFFAAA9C7)),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

// =============================================================
// CONVERSATION SCREEN
// =============================================================

class ConversationScreen extends StatefulWidget {
  final String chatId;
  final String chatName;
  final bool isGroup;
  final List<String> members;

  const ConversationScreen({
    super.key,
    required this.chatId,
    required this.chatName,
    required this.isGroup,
    required this.members,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  final Color primary = const Color(0xFF6C63FF);

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    controller.clear();

    try {
      await ChatService.instance.sendMessage(
        chatId: widget.chatId,
        text: text,
        members: widget.members,
        isGroup: widget.isGroup,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Message failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF24253B)),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: primary.withOpacity(.12),
              child: Icon(
                widget.isGroup ? Icons.groups_rounded : Icons.person_rounded,
                color: primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chatName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF24253B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.isGroup
                        ? '${widget.members.length} members'
                        : 'Private conversation',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: ChatService.instance.getMessages(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load messages'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return const Center(child: Text('Say hello 👋'));
                }

                return ListView.builder(
                  reverse: false,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();
                    final myId = FirebaseAuth.instance.currentUser!.uid;
                    final isMe = data['senderId'] == myId;

                    return _messageBubble(data, isMe);
                  },
                );
              },
            ),
          ),
          _messageInput(),
        ],
      ),
    );
  }

  Widget _messageBubble(Map<String, dynamic> data, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .76,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
        ),
        child: Text(
          data['text'] ?? '',
          style: TextStyle(
            color: isMe ? Colors.white : const Color(0xFF282941),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _messageInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        14,
        12,
        14,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F8),
                borderRadius: BorderRadius.circular(ityleRadius()),
              ),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(
                  hintText: 'Write a message...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _send,
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double ityleRadius() => 18;
}
