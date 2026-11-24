import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uniconnect_platform/utils/messages/pop_up_messages.dart';
import 'package:uniconnect_platform/view/login/auth_wrapper.dart';

class AuthServices {
  FirebaseAuth auth = FirebaseAuth.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn();

  //google sign in method
  Future<void> googleSignInMethord(BuildContext context) async {
    try {
      final GoogleSignInAccount? account = await googleSignIn.signIn();

      if (account == null) {
        if (context.mounted) {
          PopUpMessages().showErrorSnackBar(
            context,
            "Signed in with Google unsuccessfully!",
          );
        }

        return;
      }

      final GoogleSignInAuthentication authAcc = await account.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authAcc.accessToken,
        idToken: authAcc.idToken,
      );

      await auth.signInWithCredential(credential);
      // if (context.mounted) {
      //   Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(builder: (context) => AuthWrapper()),
      //   );
      // }

      if (context.mounted) {
        PopUpMessages().showSuccessSnackBar(
          context,
          "Signed in with Google successfully!",
        );
      }
    } on FirebaseAuthException catch (error) {
      // if (context.mounted) {

      // }
    } catch (error) {
      if (context.mounted) {
        PopUpMessages().showErrorSnackBar(
          context,
          "Signed in with Google unsuccessfully!",
        );
      }
    }
  }

  // get currunt user
  User get curruntUserData => auth.currentUser!;

  //anonymous login
  Future<void> anonymousUserCreate({required BuildContext context}) async {
    try {
      Future.delayed(Duration(seconds: 1));
      await auth.signInAnonymously();
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AuthWrapper()),
        );
      }
      PopUpMessages().showSuccessSnackBar(
        context,
        'Account created successfully!',
      );
    } catch (error) {
      print(error.toString());
    }
  }

  //email Login
  Future<void> emailSignIn({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AuthWrapper()),
        );
      }
    } catch (error) {
      print(error.toString());
    }
  }

  //register user using email and password
  Future<void> createUserUsingEmail({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (error) {
      print(error.toString());
    }
  }

  //log out
  Future<void> logOut({required BuildContext context}) async {
    try {
      final user = auth.currentUser;

      // Google user
      if (user != null &&
          user.providerData.any(
            (provider) => provider.providerId == 'google.com',
          )) {
        try {
          await googleSignIn.signOut();
        } catch (e) {
          debugPrint('Google sign out error: $e');
        }
      }

      // Logout all users from Firebase
      await auth.signOut();

      if (context.mounted) {
        PopUpMessages().showSuccessSnackBar(context, "Log Out Successful");
      }
    } catch (e) {
      debugPrint('Logout error: $e');

      if (context.mounted) {
        PopUpMessages().showErrorSnackBar(
          context,
          "Logout failed. Please try again.",
        );
      }
    }
  }
}
