import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/utils/messages/pop_up_messages.dart';

class AuthServices {
  FirebaseAuth auth = FirebaseAuth.instance;

  //anonymous login
  Future<void> anonymousUserCreate({required BuildContext context}) async {
    try {
      Future.delayed(Duration(seconds: 2));
      await auth.signInAnonymously();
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
    required String email,
    required String password,
  }) async {
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (error) {
      print(error.toString());
    }
  }

  //register user using email and password
  Future<void> createUserUsingEmail({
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
}
