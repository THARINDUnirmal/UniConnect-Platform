import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/login/auth_wrapper.dart';
import 'package:uniconnect_platform/widgets/custom_text_field.dart';
import 'package:uniconnect_platform/widgets/svg_icon_widget.dart';

class SignInScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool isRememberMe = false;
  bool _obscurePassword = true;
  bool _isLogin = true;
  bool _isLoading = false;
  bool _googleLoading = false;
  bool _anonymusLoading = false;

  //save user data in firebase cloud_firestore
  Future<void> saveUserData({required UserModel userData}) async {
    await UserFirebaseServices().saveUser(userData);
  }

  //formKey
  final _formKey = GlobalKey<FormState>();

  //TextEditingControllers
  final TextEditingController _emailContraller = TextEditingController();
  final TextEditingController _passwordContraller = TextEditingController();
  final TextEditingController _nameContraller = TextEditingController();

  @override
  void dispose() {
    _emailContraller.dispose();
    _nameContraller.dispose();
    _passwordContraller.dispose();
    super.dispose();
  }

  //email login function
  Future<void> emailLogin({
    required BuildContext context,
    required String userEmail,
    required String userPassword,
  }) async {
    try {
      await AuthServices().emailSignIn(
        context: context,
        email: userEmail,
        password: userPassword,
      );
    } catch (error) {}
  }

  //email register function
  Future<void> registerEmail({
    required BuildContext context,
    required String userEmail,
    required String userPassword,
  }) async {
    try {
      await AuthServices().createUserUsingEmail(
        context: context,
        email: userEmail,
        password: userPassword,
      );
    } catch (error) {}
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 26, 144, 97),
              Color.fromARGB(255, 2, 43, 28),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50),
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 80,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_back_ios, color: Colors.white),
                              Text(
                                "Back",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                    Text(
                      _isLogin
                          ? "Welcome Back To\nUni Connect"
                          : "Create Your\nAccount",
                      style: TextStyle(
                        fontSize: 25,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      _isLogin
                          ? "Login to continue your journey"
                          : "Create Account to continue your journey",
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),

              Container(
                height: height * 0.9,
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    _isLogin
                        ? Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Sign In",
                                  style: TextStyle(
                                    fontSize: 25,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 20),
                                CustomTextField(
                                  controller: _emailContraller,
                                  title: "Email",
                                  hitText: "Enter your Email",
                                  obscureText: false,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your email';
                                    }

                                    final emailRegex = RegExp(
                                      r'^[\w\.-]+@[\w\.-]+\.\w+$',
                                    );

                                    if (!emailRegex.hasMatch(value.trim())) {
                                      return 'Please enter a valid email';
                                    }

                                    return null;
                                  },
                                ),
                                CustomTextField(
                                  controller: _passwordContraller,
                                  title: "Password",
                                  hitText: "Enter your Password",
                                  obscureText: _obscurePassword ? true : false,
                                  onTap: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  icon: _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }

                                    if (value.length < 8) {
                                      return 'Password must be at least 8 characters';
                                    }

                                    if (!RegExp(r'[A-Z]').hasMatch(value)) {
                                      return 'Password must contain an uppercase letter';
                                    }

                                    if (!RegExp(r'[a-z]').hasMatch(value)) {
                                      return 'Password must contain a lowercase letter';
                                    }

                                    if (!RegExp(r'[0-9]').hasMatch(value)) {
                                      return 'Password must contain a number';
                                    }

                                    return null;
                                  },
                                ),
                              ],
                            ),
                          )
                        : Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Sign Up",
                                  style: TextStyle(
                                    fontSize: 25,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 20),
                                CustomTextField(
                                  controller: _nameContraller,
                                  title: "Full Name",
                                  hitText: "Enter your Name",
                                  obscureText: false,
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return "Please Enater Name";
                                    } else {
                                      return null;
                                    }
                                  },
                                ),
                                CustomTextField(
                                  controller: _emailContraller,
                                  title: "Email",
                                  hitText: "Enter your Email",
                                  obscureText: false,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your email';
                                    }

                                    final emailRegex = RegExp(
                                      r'^[\w\.-]+@[\w\.-]+\.\w+$',
                                    );

                                    if (!emailRegex.hasMatch(value.trim())) {
                                      return 'Please enter a valid email';
                                    }

                                    return null;
                                  },
                                ),
                                CustomTextField(
                                  controller: _passwordContraller,
                                  title: "Password",
                                  hitText: "Enter your Password",
                                  obscureText: _obscurePassword ? true : false,
                                  onTap: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  icon: _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }

                                    if (value.length < 8) {
                                      return 'Password must be at least 8 characters';
                                    }

                                    if (!RegExp(r'[A-Z]').hasMatch(value)) {
                                      return 'Password must contain an uppercase letter';
                                    }

                                    if (!RegExp(r'[a-z]').hasMatch(value)) {
                                      return 'Password must contain a lowercase letter';
                                    }

                                    if (!RegExp(r'[0-9]').hasMatch(value)) {
                                      return 'Password must contain a number';
                                    }

                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),

                    _isLogin
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () {},
                                child: Text(
                                  "Forget Password?",
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: AppColors.appLightGreenColor
                                        .withOpacity(0.9),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(),
                    SizedBox(height: 30),
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_isLogin) {
                            if (_formKey.currentState!.validate()) {
                              setState(() {
                                _isLoading = true;
                              });
                              await emailLogin(
                                userEmail: _emailContraller.text.trim(),
                                userPassword: _passwordContraller.text.trim(),
                                context: context,
                              );

                              setState(() {
                                _isLoading = false;
                              });
                            }
                          } else {
                            if (_formKey.currentState!.validate()) {
                              setState(() {
                                _isLoading = true;
                              });

                              try {
                                await registerEmail(
                                  userEmail: _emailContraller.text.trim(),
                                  userPassword: _passwordContraller.text.trim(),
                                  context: context,
                                );

                                User user = AuthServices().curruntUserData;

                                UserModel userD = UserModel(
                                  userId: user.uid,
                                  name: _nameContraller.text.trim(),
                                  university: "",
                                  photoUrl: user.photoURL ?? "",
                                  bio: "",
                                  followersCount: 0,
                                  postCount: 0,
                                  followingCount: 0,
                                  savedPost: [],
                                  userPost: [],
                                  backgroundImageUrl: "",
                                  userEmail: user.email ?? "No Email",
                                  savedJobs: [],
                                  userFriends: [],
                                  isUserVerified: true,
                                  accountCreateDate: DateTime.now(),
                                );

                                await saveUserData(userData: userD);

                                if (!mounted) return;

                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AuthWrapper(),
                                  ),
                                );

                                _emailContraller.clear();
                                _nameContraller.clear();
                                _passwordContraller.clear();
                              } catch (e) {
                                debugPrint("Registration Error: $e");
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                }
                              }
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff1f7551),
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.3,
                            vertical: height * 0.015,
                          ),
                        ),
                        child: _isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text(
                                _isLogin ? "Login" : "Create",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: width * 0.2, child: Divider()),
                        Text(
                          "  Or Continue with  ",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: width * 0.2, child: Divider()),
                      ],
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            setState(() {
                              _googleLoading = true;
                            });

                            await AuthServices().googleSignInMethord(context);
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
                              userPost: [],
                              backgroundImageUrl: "",
                              userEmail: user.email ?? "No Email",
                              savedJobs: [],
                              userFriends: [],
                              isUserVerified: true,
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
                            setState(() {
                              _googleLoading = false;
                            });
                          },
                          child: SvgIconWidget(
                            imageUrl: "assets/icons/google-icon.svg",
                            isLoading: _googleLoading,
                          ),
                        ),
                        SizedBox(width: 20),
                        GestureDetector(
                          onTap: () async {
                            setState(() {
                              _anonymusLoading = true;
                            });

                            await AuthServices().anonymousUserCreate(
                              context: context,
                            );
                            setState(() {
                              _anonymusLoading = false;
                            });
                          },
                          child: SvgIconWidget(
                            imageUrl: "assets/icons/anonymous icon.svg",
                            isLoading: _anonymusLoading,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLogin
                              ? "Don’t have an account?"
                              : "Already have an account?",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            if (_isLogin) {
                              setState(() {
                                _isLogin = false;
                                _emailContraller.clear();
                                _nameContraller.clear();
                                _passwordContraller.clear();
                              });
                            } else {
                              setState(() {
                                _isLogin = true;
                                _emailContraller.clear();
                                _nameContraller.clear();
                                _passwordContraller.clear();
                              });
                            }
                          },
                          child: Text(
                            _isLogin ? " Sign up" : " Sign In",
                            style: TextStyle(
                              color: AppColors.appLightGreenColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
