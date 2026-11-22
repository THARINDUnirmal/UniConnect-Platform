import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/chat_service.dart';

class ConversationScreen extends StatefulWidget {
  final String chatId;
  final UserModel friend;

  const ConversationScreen({
    super.key,
    required this.chatId,
    required this.friend,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _messageController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final ChatFirebaseServices _chat = ChatFirebaseServices.instance;

  static const Color primary = Color(0xFF087F5B);
  static const Color background = Color(0xFFF4F8F5);

  bool _sending = false;
  bool _blocked = false;

  StreamSubscription? _messageSubscription;
  StreamSubscription? _blockSubscription;

  String get myId => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();

    _blockSubscription = _chat.blockedStatusStream(widget.friend.userId).listen(
      (value) {
        if (mounted) {
          setState(() => _blocked = value);
        }
      },
    );

    _messageSubscription = _chat.messagesStream(widget.chatId).listen((
      snapshot,
    ) {
      _chat.markAsRead(widget.chatId);

      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _blockSubscription?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();

    if (text.isEmpty || _sending || _blocked) return;

    setState(() => _sending = true);

    try {
      await _chat.sendMessage(
        chatId: widget.chatId,
        receiverId: widget.friend.userId,
        text: text,
      );

      _messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _toggleBlock() async {
    final shouldBlock = !_blocked;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(shouldBlock ? 'Block user?' : 'Unblock user?'),
        content: Text(
          shouldBlock
              ? 'This user will not be able to exchange messages with you.'
              : 'You will be able to exchange messages again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: shouldBlock ? Colors.red : primary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(shouldBlock ? 'Block' : 'Unblock'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      if (shouldBlock) {
        await _chat.blockUser(widget.friend.userId);
      } else {
        await _chat.unblockUser(widget.friend.userId);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(shouldBlock ? 'User blocked.' : 'User unblocked.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _deleteMessage(String messageId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text('This message will be deleted for everyone.'),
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

    if (confirmed != true) return;

    try {
      await _chat.deleteMessage(chatId: widget.chatId, messageId: messageId);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _chat.messagesStream(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load messages.'));
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: primary),
                  );
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return _emptyChat();
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final doc = messages[index];
                    final data = doc.data();

                    final isMe = data['senderId'] == myId;

                    return _messageBubble(data, doc.id, isMe);
                  },
                );
              },
            ),
          ),
          if (_blocked) _blockedBanner() else _messageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: const BackButton(color: Color(0xFF1C3027)),
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: const Color(0xFFE4F2E9),
            backgroundImage: widget.friend.photoUrl.isNotEmpty
                ? NetworkImage(widget.friend.photoUrl)
                : null,
            child: widget.friend.photoUrl.isEmpty
                ? const Icon(Icons.person, color: primary)
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.friend.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3027),
                  ),
                ),
                Text(
                  _blocked ? 'Unavailable' : 'UniConnect',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'block') _toggleBlock();
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  Icon(
                    _blocked ? Icons.lock_open : Icons.block,
                    color: _blocked ? primary : Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(_blocked ? 'Unblock user' : 'Block user'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _messageBubble(
    Map<String, dynamic> data,
    String messageId,
    bool isMe,
  ) {
    final deleted = data['isDeleted'] == true;
    final text = (data['text'] ?? '').toString();

    final timestamp = data['timestamp'];

    DateTime? date;

    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: isMe && !deleted ? () => _deleteMessage(messageId) : null,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * .78,
          ),
          margin: const EdgeInsets.only(bottom: 11),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: isMe ? primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isMe ? 18 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.025),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: isMe ? Colors.white : const Color(0xFF25372E),
                  fontStyle: deleted ? FontStyle.italic : FontStyle.normal,
                ),
              ),
              if (date != null) ...[
                const SizedBox(height: 5),
                Text(
                  '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 9,
                    color: isMe ? Colors.white70 : Colors.grey.shade500,
                  ),
                ),
              ],
            ],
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
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDF1EE))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  hintText: 'Write a message...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sending ? null : _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: _sending ? Colors.grey.shade400 : primary,
                borderRadius: BorderRadius.circular(17),
              ),
              child: _sending
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blockedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      color: Colors.white,
      child: Column(
        children: [
          const Icon(Icons.block_rounded, color: Colors.red, size: 25),
          const SizedBox(height: 7),
          const Text(
            'Messaging is unavailable',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          TextButton(
            onPressed: _toggleBlock,
            child: const Text('Manage block settings'),
          ),
        ],
      ),
    );
  }

  Widget _emptyChat() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 80,
            width: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFE3F1E8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.waving_hand_rounded,
              color: primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'Say hello!',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF20372B),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Start a conversation with ${widget.friend.name}.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
