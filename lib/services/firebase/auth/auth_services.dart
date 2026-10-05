import 'package:firebase_auth/firebase_auth.dart';

class AuthServices {
  FirebaseAuth auth = FirebaseAuth.instance;

  //anonymous login
  Future<void> anonymousUserCreate() async {
    try {
      await auth.signInAnonymously();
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
