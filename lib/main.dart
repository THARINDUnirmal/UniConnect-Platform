import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniconnect_platform/view/login/select_login_screen.dart';
import 'package:uniconnect_platform/view/login/sign_in_screen.dart';
import 'package:uniconnect_platform/view/main_screen/main_screen.dart';
import 'package:uniconnect_platform/view/onboarding_screens/onboarding_screen.dart';
import 'package:uniconnect_platform/view/onboarding_screens/splash_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: GoogleFonts.poppins().fontFamily,
        scaffoldBackgroundColor: Color(0xfff5fdfa),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Color(0xfffefefe),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: OnboardingScreen(),
    );
  }
}
