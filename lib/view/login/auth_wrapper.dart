import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';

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

    final isFirstTime = prefs.getBool('isFirstTime') ?? true;

    if (isFirstTime) {
      await prefs.setBool('isFirstTime', false);
    }

    return isFirstTime;
  }

  // Check account status only for registered users
  Future<bool> checkAccountStatus(String userId) async {
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .get();

    if (!userDoc.exists) {
      throw Exception('User profile not found.');
    }

    return userDoc.data()?['isDisabled'] == true;
  }

  Future<void> _logout({required BuildContext context}) async {
    await AuthServices().logOut(context: context);
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AuthWrapper()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Authentication loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Authentication error
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text(snapshot.error.toString())));
        }

        // Logged-in user
        if (snapshot.hasData) {
          final user = snapshot.data!;

          // Anonymous user
          // No Firestore document checking or saving
          if (user.isAnonymous) {
            return const MainScreen();
          }

          // Registered user - check account status
          return FutureBuilder<bool>(
            future: checkAccountStatus(user.uid),
            builder: (context, statusSnapshot) {
              if (statusSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (statusSnapshot.hasError) {
                return Scaffold(
                  body: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: Text(
                          'Unable to verify account status.\n'
                          'Please try again.\n\n'
                          '${statusSnapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await _logout(context: context);
                          },
                          child: const Text('Logout'),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Suspended registered user
              if (statusSnapshot.data == true) {
                return const SuspendedAccountScreen();
              }

              // Active registered user
              return const MainScreen();
            },
          );
        }

        // Not logged in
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
            }

            return const SelectLoginScreen();
          },
        );
      },
    );
  }
}

class SuspendedAccountScreen extends StatelessWidget {
  const SuspendedAccountScreen({super.key});

  Future<void> _logout({required BuildContext context}) async {
    await AuthServices().logOut(context: context);
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AuthWrapper()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.gpp_bad_outlined, size: 85, color: Colors.red),
                const SizedBox(height: 24),
                const Text(
                  'Account Suspended',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your UniConnect account has been suspended '
                  'by the administration. Please contact the '
                  'support team for further assistance.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await _logout(context: context);
                    },
                    child: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
