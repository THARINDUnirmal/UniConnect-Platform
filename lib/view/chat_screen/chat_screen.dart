import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/chat_model.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';

class ChatScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final bool _isLoading = false;

  //text contraller
  TextEditingController messageTextContraller = TextEditingController();

  List<ChatModel> chatList = [
    ChatModel(
      message: "Hellow Tharindu..",
      isMyMessage: false,
      messageColor: AppColors.appLightGreenColor,
    ),
    ChatModel(message: "Hi", isMyMessage: true, messageColor: Colors.blue),
    ChatModel(
      message: "How can i help you?",
      isMyMessage: false,
      messageColor: AppColors.appLightGreenColor,
    ),
  ];
  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                          offset: Offset(-65, -15),
                          child: Image.asset(
                            "assets/images/uni connect text.png",
                            width: width * 0.8,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Icon(Icons.more_vert),
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 35, left: 5),
                    child: Text(
                      "Your University Community",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.appLightGreenColor,
                      ),
                    ),
                  ),
                ],
              ),

              //todo: Chat
              Expanded(
                child: Column(
                  children: [
                    ListView.builder(
                      itemCount: chatList.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        ChatModel singleChat = chatList[index];
                        return Align(
                          alignment: singleChat.isMyMessage
                              ? AlignmentGeometry.centerRight
                              : AlignmentGeometry.centerLeft,
                          child: Container(
                            margin: EdgeInsets.only(bottom: 10),
                            padding: EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              color: singleChat.messageColor,
                            ),
                            child: Text(
                              singleChat.message,
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 173, 237, 224),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.07),
                        ),
                      ),
                      child: TextField(
                        controller: messageTextContraller,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.newline,
                        style: const TextStyle(fontSize: 15),
                        decoration: const InputDecoration(
                          hintText: 'Message UC AI..',
                          hintStyle: TextStyle(color: Colors.black38),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                        onSubmitted: (_) {},
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {},
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _isLoading
                            ? Colors.white12
                            : const Color(0xFF6C63FF),
                        shape: BoxShape.circle,
                      ),
                      child: _isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(15),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_upward, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
