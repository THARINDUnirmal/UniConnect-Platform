import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/main_screen/ai_screen.dart';
import 'package:uniconnect_platform/view/main_screen/home_screen.dart';
import 'package:uniconnect_platform/view/main_screen/post_create_screen.dart';
import 'package:uniconnect_platform/view/main_screen/profile_screen.dart';
import 'package:uniconnect_platform/view/main_screen/explore_screen.dart';
import 'package:uniconnect_platform/view/single_screens/animated_button.dart';

class MainScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Widget> mainPages = [
    HomeScreen(),
    ExploreScreen(),
    PostCreateScreen(),
    AiScreen(),
    ProfileScreen(),
  ];
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mainPages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: AppColors.appLightGreenColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (value) {
          setState(() {
            selectedIndex = value;
          });
        },

        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/icons/house.svg",
              colorFilter: ColorFilter.mode(
                selectedIndex == 0 ? AppColors.appLightGreenColor : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/icons/brain-circuit.svg",
              colorFilter: ColorFilter.mode(
                selectedIndex == 1 ? AppColors.appLightGreenColor : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Explore",
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selectedIndex == 2
                    ? Colors.blue
                    : const Color.fromARGB(255, 7, 113, 20),
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                "assets/icons/plus.svg",
                colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
            label: "",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/icons/astroid.svg",
              colorFilter: ColorFilter.mode(
                selectedIndex == 3 ? AppColors.appLightGreenColor : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "UC AI",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/icons/user.svg",
              colorFilter: ColorFilter.mode(
                selectedIndex == 4 ? AppColors.appLightGreenColor : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
