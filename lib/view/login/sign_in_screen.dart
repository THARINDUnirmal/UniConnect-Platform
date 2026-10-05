import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/main_screen/home_screen.dart';
import 'package:uniconnect_platform/view/main_screen/main_screen.dart';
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

  //formKey
  final _formKey = GlobalKey<FormState>();

  //TextEditingControllers
  final TextEditingController _emailContraller = TextEditingController();
  final TextEditingController _passwordContraller = TextEditingController();
  final TextEditingController _nameContraller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Stack(
                  children: [
                    Center(
                      child: Image.asset(
                        "assets/images/uni connect text.png",
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: 100,
                      ),
                    ),
                    Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.7,
                        child: Column(
                          children: [
                            SizedBox(height: 60),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  "• Connect",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.appDarkGreenColor,
                                  ),
                                ),
                                Text(
                                  "• Share",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.appDarkGreenColor,
                                  ),
                                ),
                                Text(
                                  "• Grow",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.appDarkGreenColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),
                Text(
                  _isLogin ? "Welcome Back !" : "Create Your Account",
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                Text(
                  _isLogin
                      ? "Login to continue your journey"
                      : "Create Account to continue your journey",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
                ),
                SizedBox(height: 40),

                _isLogin
                    ? Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              controller: _emailContraller,
                              title: "Email",
                              hitText: "Enter your Email",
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
                            CustomTextField(
                              controller: _nameContraller,
                              title: "Full Name",
                              hitText: "Enter your Name",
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
                                color: AppColors.appLightGreenColor.withOpacity(
                                  0.9,
                                ),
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
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => MainScreen()),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.appLightGreenColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.3,
                        vertical: height * 0.015,
                      ),
                    ),
                    child: Text(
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
                    SvgIconWidget(imageUrl: "assets/icons/google-icon.svg"),
                    SizedBox(width: 20),
                    SvgIconWidget(imageUrl: "assets/icons/anonymous icon.svg"),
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
                          });
                        } else {
                          setState(() {
                            _isLogin = true;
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
        ),
      ),
    );
  }
}
