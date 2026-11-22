import 'package:flutter/material.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/login/select_login_screen.dart';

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
  int initialPage = 0;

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
            onPageChanged: (value) {
              setState(() {
                initialPage = value;
              });
            },
            itemBuilder: (context, index) {
              Map<String, String> indexData = onboardData[index];
              return Stack(
                children: [
                  Image.asset(indexData["Image"].toString()),
                  Container(
                    width: width * 1,
                    height: height * 0.82,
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
                    bottom: height * 0.14,
                    child: SizedBox(
                      width: width * 1,
                      child: Column(
                        children: [
                          Text(
                            indexData["Title"].toString(),
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: AppColors.appDarkGreenColor,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            textAlign: TextAlign.center,
                            indexData["Description"].toString(),
                            style: TextStyle(
                              fontSize: 16,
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
          Positioned(
            top: 50,
            right: 10,
            child: GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SelectLoginScreen()),
                );
              },
              child: Container(
                width: 90,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white,
                ),
                child: Center(
                  child: Text(
                    "Skip >",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            child: SizedBox(
              width: width * 1,
              child: anmitaedWidget(index: initialPage),
            ),
          ),
          Positioned(
            bottom: 25,
            child: SizedBox(
              width: width * 1,
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (initialPage == 2) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SelectLoginScreen(),
                        ),
                      );
                    } else {
                      contraller.nextPage(
                        duration: Duration(seconds: 1),
                        curve: Curves.easeIn,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.appLightGreenColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: initialPage == 2
                          ? width * 0.27
                          : width * 0.35,
                      vertical: height * 0.01,
                    ),
                  ),
                  child: Text(
                    initialPage == 2 ? "Get Started" : "Next",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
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

Widget anmitaedWidget({required int index}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      AnimatedContainer(
        margin: EdgeInsets.only(right: 5),
        duration: Duration(milliseconds: 800),
        width: index == 0 ? 30 : 10,
        height: 6,
        decoration: BoxDecoration(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
      AnimatedContainer(
        margin: EdgeInsets.only(right: 5),
        duration: Duration(milliseconds: 800),
        width: index == 1 ? 30 : 10,
        height: 6,
        decoration: BoxDecoration(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
      AnimatedContainer(
        margin: EdgeInsets.only(right: 5),
        duration: Duration(milliseconds: 800),
        width: index == 2 ? 30 : 10,
        height: 6,
        decoration: BoxDecoration(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    ],
  );
}
