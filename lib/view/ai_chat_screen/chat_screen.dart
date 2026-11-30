import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uniconnect_platform/models/ai_chat_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/ai_config_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<AiChatMessage> _messages = [];

  static const String model = 'gemini-3.6-flash';

  bool _isLoading = false;

  // UniConnect colors
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFEAF5EC);
  static const Color backgroundColor = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF1C261F);
  static const Color textMuted = Color(0xFF7B877E);

  // SEND MESSAGE
  Future<void> sendMessage() async {
    final message = _controller.text.trim();

    if (message.isEmpty || _isLoading) return;

    _controller.clear();

    setState(() {
      _messages.add(AiChatMessage(text: message, isUser: true));
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final aiConfigService = AiConfigService();

      final String? apiKey = await aiConfigService.getGeminiApiKey();

      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/'
          '$model:generateContent?key=$apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': message},
              ],
            },
          ],
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidates = data['candidates'];

        if (candidates != null && candidates.isNotEmpty) {
          final parts = candidates[0]['content']?['parts'];

          final answer = parts != null && parts.isNotEmpty
              ? parts[0]['text'] ?? ''
              : '';

          if (answer.toString().trim().isNotEmpty) {
            setState(() {
              _messages.add(
                AiChatMessage(text: answer.toString(), isUser: false),
              );
            });
          } else {
            _showError('Gemini returned an empty response.');
          }
        } else {
          _showError('Gemini returned an empty response.');
        }
      } else {
        String errorMessage = 'Something went wrong.';

        try {
          final errorData = jsonDecode(response.body);
          errorMessage =
              errorData['error']?['message'] ??
              'Gemini API error: ${response.statusCode}';
        } catch (_) {
          errorMessage = 'Gemini API error: ${response.statusCode}';
        }

        _showError(errorMessage);
      }
    } catch (e) {
      if (mounted) {
        _showError('Connection error. Please check your internet connection.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _scrollToBottom();
      }
    }
  }

  // ERROR MESSAGE
  void _showError(String message) {
    if (!mounted) return;

    setState(() {
      _messages.add(AiChatMessage(text: '⚠️ $message', isUser: false));
    });
  }

  // CLEAR CHAT
  void clearChat() {
    if (_messages.isEmpty) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Clear conversation?',
            style: TextStyle(fontWeight: FontWeight.w700, color: textDark),
          ),
          content: const Text(
            'All messages in this conversation will be permanently removed.',
            style: TextStyle(color: textMuted, height: 1.5),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: textMuted)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                setState(() {
                  _messages.clear();
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Clear chat'),
            ),
          ],
        );
      },
    );
  }

  // SCROLL
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: _messages.isEmpty
                  ? _buildWelcomeScreen()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                      itemCount: _messages.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (_isLoading && index == _messages.length) {
                          return const TypingIndicator();
                        }

                        return MessageBubble(message: _messages[index]);
                      },
                    ),
            ),

            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 16, 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(color: Colors.black.withOpacity(0.04)),
        ),
      ),
      child: Row(
        children: [
          // Logo
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            height: MediaQuery.of(context).size.height * 0.05,
            child: Transform.translate(
              offset: Offset(-40, 15),
              child: Image.asset(
                "assets/images/uni connect text.png",
                width: MediaQuery.of(context).size.width * 0.7,
                fit: BoxFit.cover,
              ),
            ),
          ),

          const Spacer(),

          // AI badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, color: primaryGreen, size: 15),
                SizedBox(width: 5),
                Text(
                  'UC AI',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Clear chat button
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: clearChat,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.black.withOpacity(0.05)),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: textMuted,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WELCOME SCREEN
  Widget _buildWelcomeScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // AI icon
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 43,
                  color: primaryGreen,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Hello there! 👋',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'How can I help you?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                  letterSpacing: -0.7,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Ask anything, explore ideas, or learn something new with your AI assistant.',
                textAlign: TextAlign.center,
                style: TextStyle(color: textMuted, fontSize: 14, height: 1.6),
              ),

              const SizedBox(height: 30),

              // Suggestions title
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'TRY ASKING',
                  style: TextStyle(
                    fontSize: 11,
                    color: textMuted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              _suggestionCard(
                icon: Icons.code_rounded,
                title: 'Help with coding',
                message: 'Explain Flutter state management',
                iconColor: const Color(0xFF4285F4),
              ),

              const SizedBox(height: 10),

              _suggestionCard(
                icon: Icons.school_rounded,
                title: 'Learn something new',
                message: 'Explain artificial intelligence simply',
                iconColor: const Color(0xFF8B5CF6),
              ),

              const SizedBox(height: 10),

              _suggestionCard(
                icon: Icons.lightbulb_rounded,
                title: 'Get creative ideas',
                message: 'Give me ideas for a Flutter app',
                iconColor: const Color(0xFFE99B35),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SUGGESTION CARD
  Widget _suggestionCard({
    required IconData icon,
    required String title,
    required String message,
    required Color iconColor,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          _controller.text = message;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black.withOpacity(0.045)),
          ),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: textDark,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(color: textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFFADB6AE),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // INPUT AREA
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(top: BorderSide(color: Colors.black.withOpacity(0.04))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.black.withOpacity(0.06)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.025),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.newline,
                    style: const TextStyle(fontSize: 15, color: textDark),
                    decoration: const InputDecoration(
                      hintText: 'Message UC AI...',
                      hintStyle: TextStyle(
                        color: Color(0xFF9BA59D),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Send button
              GestureDetector(
                onTap: _isLoading ? null : sendMessage,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _isLoading ? const Color(0xFFB7D5BB) : primaryGreen,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGreen.withOpacity(0.18),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(15),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MESSAGE BUBBLE
class MessageBubble extends StatelessWidget {
  final AiChatMessage message;

  const MessageBubble({super.key, required this.message});

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFEAF5EC);
  static const Color textDark = Color(0xFF1C261F);

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI icon
          if (!isUser) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: primaryGreen,
              ),
            ),
            const SizedBox(width: 9),
          ],

          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: isUser ? primaryGreen : Colors.white,
                border: isUser
                    ? null
                    : Border.all(color: Colors.black.withOpacity(0.045)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 5),
                  bottomRight: Radius.circular(isUser ? 5 : 20),
                ),
                boxShadow: [
                  if (!isUser)
                    BoxShadow(
                      color: Colors.black.withOpacity(0.025),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: SelectableText(
                message.text,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.65,
                  color: isUser ? Colors.white : textDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// TYPING INDICATOR
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFEAF5EC);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: primaryGreen,
            ),
          ),

          const SizedBox(width: 9),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black.withOpacity(0.04)),
            ),
            child: const SizedBox(
              width: 32,
              height: 20,
              child: Center(
                child: Text(
                  '•••',
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 19,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
