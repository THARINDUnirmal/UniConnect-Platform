import 'package:flutter/material.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/widgets/custom_text_field.dart';

class SignInScreen extends StatefulWidget {
 const new({super.key});
  

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool isRememberMe = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    SizedBox(height: 20),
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
                            SizedBox(height: 70),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  "• Connect",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.appDarkGreenColor,
                                  ),
                                ),
                                Text(
                                  "• Share",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.appDarkGreenColor,
                                  ),
                                ),
                                Text(
                                  "• Grow",
                                  style: TextStyle(
                                    fontSize: 16,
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
                SizedBox(height: 50),
                Text(
                  "Welcome Back !",
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Login to continue your journey",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                ),
                SizedBox(height: 40),

                Form(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        title: "Email or student ID",
                        hitText: "Enter your student ID or email",
                      ),
                      CustomTextField(
                        title: "Password",
                        hitText: "Enter your password",
                        icon: Icons.pending,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: isRememberMe,
                          onChanged: (value) {
                            setState(() {
                              isRememberMe = value!;
                            });
                          },
                          activeColor: AppColors.appLightGreenColor,
                          side: BorderSide(color:Colors.black54,
                          width:1.5,
                          ),
                        ),
                        Text(
                          "Remember Me",
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.appLightGreenColor.withOpacity(
                              0.8,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        "Forget Password?",
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.appLightGreenColor.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(children: []),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
