import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:uniconnect_platform/view/main_screen/main_screen.dart';
import 'package:uniconnect_platform/view/onboarding_screens/splash_screen.dart';
import 'package:uniconnect_platform/view/login/select_login_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  Future<bool> checkFirstTimeUser() async {
    final prefs = await SharedPreferences.getInstance();

    bool isFirstTime = prefs.getBool('isFirstTime') ?? true;

    // Mark user as visited
    if (isFirstTime) {
      await prefs.setBool('isFirstTime', false);
    }

    return isFirstTime;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text(snapshot.error.toString())));
        }

        // Already logged in
        if (snapshot.hasData) {
          return const MainScreen();
        }

        // Not logged in - Check first time user
        return FutureBuilder<bool>(
          future: checkFirstTimeUser(),
          builder: (context, firstTimeSnapshot) {
            if (firstTimeSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (firstTimeSnapshot.hasError) {
              return const Scaffold(
                body: Center(child: Text('Something went wrong!')),
              );
            }

            if (firstTimeSnapshot.data == true) {
              return const SplashScreen();
            } else {
              return const SelectLoginScreen();
            }
          },
        );
      },
    );
  }
}
