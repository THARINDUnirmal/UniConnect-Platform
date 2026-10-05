import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/view/main_screen/main_screen.dart';
import 'package:uniconnect_platform/view/onboarding_screens/splash_screen.dart';

class AuthWrapper extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    FirebaseAuth authState = FirebaseAuth.instance;
    return StreamBuilder(
      stream: authState.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        } else if (snapshot.hasError) {
          return Text(snapshot.error.toString());
        } else if (snapshot.hasData) {
          return MainScreen();
        } else {
          return SplashScreen();
        }
      },
    );
  }
}
