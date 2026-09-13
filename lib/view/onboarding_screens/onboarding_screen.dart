import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  List<Map<String, String>> onboardData = [
    {
      "Image": "assets/images/onboard 1.png",
      "Title": "Meet & Connect",
      "Description":
          "Find your friends,classmates\nand new people from your university",
    },
    {
      "Image": "assets/images/onboard 2.png",
      "Title": "Share & Discover",
      "Description":
          "Post your thoughts ,photos,videos and\nbe part of the campus life",
    },
    {
      "Image": "assets/images/onboard 3.png",
      "Title": "Grow your Future",
      "Description": "Showcase your skills,experiances\nand build your professional profile",
    },
  ];
  PageController contraller = PageController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: contraller,
            itemCount: onboardData.length,
            itemBuilder: (context, index) {
              Map<String, String> indexData = onboardData[index];
              return Stack(
                children: [
                  Image.asset(indexData["Image"].toString()),
                  Container(
                    width: width * 1,
                    height: height * 0.8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Colors.transparent,
                          Colors.white,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: height * 0.15,
                    child: SizedBox(
                      width: width * 1,
                      child: Column(
                        children: [
                          Text(
                            indexData["Title"].toString(),
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            textAlign: TextAlign.center,
                            indexData["Description"].toString(),
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black54,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

Widget anmitaedWidget(int index) {
  return AnimatedContainer(duration: Duration(seconds: 1));
}
