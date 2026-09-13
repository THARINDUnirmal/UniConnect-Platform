import 'package:flutter/material.dart';

class SpashScreen extends StatelessWidget {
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
            top: 280,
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
                            "Connect",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff335a4b).withOpacity(0.7),
                            ),
                          ),
                          Text(
                            "Share",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff335a4b).withOpacity(0.7),
                            ),
                          ),
                          Text(
                            "Grow",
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
        ],
      ),
    );
  }
}
