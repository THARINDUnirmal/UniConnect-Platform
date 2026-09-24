import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/models/chat_model.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';

class ChatScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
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
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Uni Connect",
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "AI Assistant",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  Icon(Icons.more_vert),
                ],
              ),
              SizedBox(height: 20),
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
              Container(
                width: double.infinity,
                height: 65,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      offset: Offset(2, 2),
                      blurRadius: 8,
                      color: Colors.black45.withOpacity(0.2),
                    ),
                  ],
                  color: Color(0xffe8fcf2),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.amber,
                      ),
                      child: Center(child: Icon(Icons.add)),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: messageTextContraller,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.green,
                              width: 0,
                            ),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          hintText: "Type your message...",
                          hintStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black45,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          ChatModel newChatModel = ChatModel(
                            message: messageTextContraller.text.trim(),
                            isMyMessage: true,
                            messageColor: Colors.blue,
                          );

                          chatList.add(newChatModel);
                          messageTextContraller.clear();
                        });
                      },
                      child: Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xff028857),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            "assets/icons/send.svg",
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
