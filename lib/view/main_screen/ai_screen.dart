import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/chat_screen/chat_screen.dart';

class AiScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  bool chatPage = false;
  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: chatPage
              ? ChatScreen()
              : Column(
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
                            Text(
                              "Skip >",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.appLightGreenColor,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          margin: EdgeInsets.only(top: 65),
                          width: width * 1,
                          child: ClipRRect(
                            borderRadius: BorderRadiusGeometry.circular(70),
                            child: Image.asset(
                              "assets/images/ai_assistant.png",
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      width: width * 0.6,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xffe8fcf2),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 21,
                            color: Color(0xff00a468),
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Meet Your AI Assistant",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xff00a468),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    RichText(
                      text: TextSpan(
                        text: "Ask • Learn •",
                        style: TextStyle(
                          fontSize: 25,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: " Get Things Done",
                            style: TextStyle(
                              fontSize: 25,
                              color: Color(0xff00a468),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      textAlign: TextAlign.center,
                      "Your UniConnect Al is here to help you with\nstudy tips, university information, schedules,\nanswers and much more — anytime, anywhere.",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.appDarkGreenColor,
                      ),
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        featureItemWidget(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: 'Quick\nAnswers',
                        ),
                        featureItemWidget(
                          icon: Icons.menu_book_outlined,
                          title: 'Study\nSupport',
                        ),

                        featureItemWidget(
                          icon: Icons.lightbulb_outline_rounded,
                          title: 'Suggestions',
                        ),
                      ],
                    ),
                    SizedBox(height: 50),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              chatPage = true;
                            });
                          },
                          child: Container(
                            width: width * 0.4,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Color(0xff028857),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    "assets/icons/message-circle.svg",
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Start Chat ",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

Widget featureItemWidget({required String title, required IconData icon}) {
  return SizedBox(
    width: 70,
    child: Column(
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: const Color(0xFFE4F8EE),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(icon, size: 40, color: const Color(0xFF00A86B)),
        ),

        const SizedBox(height: 14),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: Color(0xFF073E36),
          ),
        ),
      ],
    ),
  );
}
