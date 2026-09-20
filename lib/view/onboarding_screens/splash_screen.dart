import 'package:flutter/material.dart';
import 'package:uniconnect_platform/view/onboarding_screens/onboarding_screen.dart';

class SplashScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/spash screen background.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 130,
            child: SizedBox(
              width: width * 1,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(50),
                  child: Image.asset(
                    "assets/images/Logo.png",
                    width: 130,
                    height: 150,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 270,
            child: SizedBox(
              width: width * 1,
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      text: "Uni",
                      style: TextStyle(
                        color: Color(0xff00372a),
                        fontWeight: FontWeight.bold,
                        fontSize: 35,
                      ),
                      children: [
                        TextSpan(
                          text: "Connect",
                          style: TextStyle(
                            color: Color(0xff0aa646),
                            fontWeight: FontWeight.bold,
                            fontSize: 35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: 400,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "• Connect",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff335a4b).withOpacity(0.7),
                            ),
                          ),
                          Text(
                            "• Share",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff335a4b).withOpacity(0.7),
                            ),
                          ),
                          Text(
                            "• Grow",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff335a4b).withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: width * 1,
            height: height * 1,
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
            bottom: 40,
            child: SizedBox(
              width: width * 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    textAlign: TextAlign.center,
                    "Your University Commiunity\nin One Place",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OnboardingScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.arrow_right_alt_outlined,
                          size: 30,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
