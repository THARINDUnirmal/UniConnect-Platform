import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/view/login/auth_wrapper.dart';
import 'package:uniconnect_platform/view/login/email_sign_in_screen.dart';

class SelectLoginScreen extends StatefulWidget {
  const SelectLoginScreen({super.key});

  @override
  State<SelectLoginScreen> createState() => _SelectLoginScreenState();
}

class _SelectLoginScreenState extends State<SelectLoginScreen> {
  bool anonymousLoading = false;
  bool googleLoading = false;

  //save user data in firebase cloud_firestore
  Future<void> saveUserData({required UserModel userData}) async {
    await UserFirebaseServices().saveUser(userData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset("assets/images/loginback.png", fit: BoxFit.cover),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 1,
                      height: MediaQuery.of(context).size.height * 0.21,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xff004730), Color(0xff005c32)],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.053,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 1,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.95,
                      height: 460,
                      padding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.white, width: 2),
                          left: BorderSide(color: Colors.white, width: 2),
                        ),
                        color: Color.fromARGB(255, 239, 241, 242),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset("assets/images/Logo.png", width: 55),
                          SizedBox(height: 10),
                          Text(
                            "Your Campus. Your Community.",
                            style: GoogleFonts.lobster(
                              fontSize: 30,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Connect with students, discover opportunities, and grow together—anytime, anywhere.",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          SizedBox(height: 20),
                          InkWell(
                            onTap: () async {
                              try {
                                setState(() {
                                  anonymousLoading = true;
                                });
                                await AuthServices().anonymousUserCreate(
                                  context: context,
                                );
                              } catch (error) {
                                print(error);
                              } finally {
                                setState(() {
                                  anonymousLoading = true;
                                });
                              }
                            },
                            child: buttonWidget(
                              isLoading: anonymousLoading,
                              imageUrl: "assets/icons/anonymous icon.svg",
                              text: "Continue with Guest ",
                              isBlack: true,
                              color: Colors.white,
                            ),
                          ),

                          InkWell(
                            onTap: () async {
                              try {
                                setState(() {
                                  googleLoading = true;
                                });
                                await AuthServices().googleSignInMethord(
                                  context,
                                );
                                User user = AuthServices().curruntUserData;
                                UserModel userD = UserModel(
                                  userId: user.uid,
                                  name: user.displayName ?? "No Name",
                                  university: "",
                                  photoUrl: user.photoURL!,
                                  bio: "",
                                  followersCount: 0,
                                  postCount: 0,
                                  followingCount: 0,
                                  savedPost: [],
                                  backgroundImageUrl: "",
                                  userEmail: user.email ?? "No Email",
                                  savedJobs: [],
                                  userFriends: [],
                                  isUserVerified: false,
                                  accountCreateDate: DateTime.now(),
                                );
                                await saveUserData(userData: userD);

                                //navigate
                                if (context.mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AuthWrapper(),
                                    ),
                                  );
                                }
                              } catch (error) {
                                print(error);
                              } finally {
                                setState(() {
                                  googleLoading = false;
                                });
                              }
                            },
                            child: buttonWidget(
                              isLoading: googleLoading,
                              imageUrl: "assets/icons/google-icon.svg",
                              text: "Continue with Google",
                              isBlack: false,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EmailSignInScreen(),
                                ),
                              );
                            },
                            child: buttonWidget(
                              isLoading: false,
                              imageUrl: "assets/icons/mail.svg",
                              text: "Continue with Email ",
                              isBlack: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget buttonWidget({
  required String imageUrl,
  required String text,
  required bool isBlack,
  required bool isLoading,
  Color? color,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: 10),
    width: double.infinity,
    height: 58,
    decoration: BoxDecoration(
      boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black12)],
      borderRadius: BorderRadius.circular(1000),
      color: isBlack ? Colors.black : Colors.white,
    ),
    child: isLoading
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: isBlack ? Colors.white : Colors.black,
              ),
              SizedBox(width: 15),
              Text(
                "Login . . .",
                style: TextStyle(
                  color: isBlack ? Colors.white : Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(imageUrl, width: 25, color: color),
              SizedBox(width: 10),
              Text(
                text,
                style: TextStyle(
                  color: isBlack ? Colors.white : Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
  );
}
