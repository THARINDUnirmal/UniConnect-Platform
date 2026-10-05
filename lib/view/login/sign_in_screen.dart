import 'package:flutter/material.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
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
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MainScreen(),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff1f7551),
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
                        SvgIconWidget(
                          imageUrl: "assets/icons/anonymous icon.svg",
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
            ],
          ),
        ),
      ),
    );
  }
}
