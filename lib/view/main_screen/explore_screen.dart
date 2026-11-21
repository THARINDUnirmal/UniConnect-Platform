import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';
import 'package:uniconnect_platform/view/single_screens/groups_screen.dart';
import 'package:uniconnect_platform/view/single_screens/jobs_screen.dart';
import 'package:uniconnect_platform/view/single_screens/events_screen.dart';
import 'package:uniconnect_platform/view/game/uniconnect_learn_play.dart';

class ExploreScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  bool selected = false;
  int index = 0;
  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: width * 0.7,
                          height: height * 0.1,
                          child: Transform.translate(
                            offset: Offset(-65, -15),
                            child: Image.asset(
                              "assets/images/uni connect text.png",
                              width: width * 0.8,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Icon(Icons.notifications_outlined),
                        Icon(Icons.search),
                      ],
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 60),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Explore",
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Discover people. groups, opportunities\nand more...",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      filterWidget(
                        onTap: () {
                          setState(() {
                            index = 0;
                          });
                        },
                        selected: index == 0 ? true : false,
                        text: "All",
                        iconUrl: "assets/icons/compass.svg",
                      ),
                      filterWidget(
                        onTap: () {
                          setState(() {
                            index = 1;
                          });

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GroupsScreen(),
                            ),
                          );
                        },
                        selected: index == 1 ? true : false,
                        text: "Groups",
                        iconUrl: "assets/icons/group.svg",
                      ),
                      filterWidget(
                        onTap: () {
                          setState(() {
                            index = 2;
                          });
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => JobsScreen(),
                            ),
                          );
                        },
                        selected: index == 2 ? true : false,
                        text: "Jobs",
                        iconUrl: "assets/icons/briefcase-business.svg",
                      ),
                      filterWidget(
                        onTap: () {
                          setState(() {
                            index = 3;
                          });
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GameHubScreen(),
                            ),
                          );
                        },
                        selected: index == 3 ? true : false,
                        text: "Game",
                        iconUrl: "assets/icons/file-text.svg",
                      ),
                      filterWidget(
                        onTap: () {
                          setState(() {
                            index = 4;
                          });
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EventsScreen(),
                            ),
                          );
                        },
                        selected: index == 4 ? true : false,
                        text: "Events",
                        iconUrl: "assets/icons/calendar-days.svg",
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(20),
                  child: Image.asset(
                    "assets/images/university.png",
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  "Popular Groups",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        groupCard(
                          groupName: "Cormputer Science",
                          imageUrl: "https://tse2.mm.bing.net/th/id/OIP.8mpvkgeRcr4ceW9IdbVPLgHaHW?r=0&pid=ImgDet&w=184&h=182&c=7&dpr=1.3&o=7&rm=3",
                          memberCount: "1.5k",
                          width: width,
                        ),
                        groupCard(
                          groupName: "Flutter\nDevelopers",
                          imageUrl: "https://th.bing.com/th?q=Flutter+App+Logo+Icon&w=120&h=120&c=1&rs=1&qlt=70&r=0&o=7&cb=1&dpr=1.3&pid=InlineBlock&rm=3&mkt=en-WW&cc=LK&setlang=en&adlt=moderate&t=1&mw=247",
                          memberCount: "1.9k",
                          width: width,
                        ),
                        groupCard(
                          groupName: "Job Opportunities",
                          imageUrl: "https://th.bing.com/th/id/OIP.davcDlBGs4gGtv9IfYAQogHaE8?w=237&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
                          memberCount: "1.5k",
                          width: width,
                        ),
                        // groupCard(
                        //   groupName: "Cornputer Science",
                        //   memberCount: "1.5k",
                        //   width: width,
                        // ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  "Trending Posts",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget groupCard({
  required double width,
  required String groupName,
  required String memberCount,
  required String imageUrl,
}) {
  return Container(
    width: width * 0.33,
    padding: EdgeInsets.all(10),
    margin: EdgeInsets.only(right: 15),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: Colors.white,
      boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black26)],
    ),
    child: Column(
      children: [
        CircleAvatar(radius: 40, backgroundImage: NetworkImage(imageUrl)),
        SizedBox(height: 10),
        Text(
          textAlign: TextAlign.center,
          groupName,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              "assets/icons/group.svg",
              color: Colors.black38,
              width: 20,
            ),
            SizedBox(width: 5),
            Text(
              textAlign: TextAlign.center,
              "$memberCount Members",
              style: TextStyle(
                fontSize: 12,
                color: Colors.black38,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: Color(0xffe4f7f0),
            padding: EdgeInsets.symmetric(horizontal: 40),
          ),
          onPressed: () {},
          child: Text(
            "Join",
            style: TextStyle(
              color: AppColors.appDarkGreenColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget filterWidget({
  required String text,
  required String iconUrl,
  required bool selected,
  required Function()? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      margin: EdgeInsets.only(right: 10),
      padding: EdgeInsets.symmetric(horizontal: 20),
      height: 45,
      decoration: BoxDecoration(
        color: selected ? Color(0xff08885d) : Color(0xffe4f7f0),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            iconUrl,
            width: 20,
            color: selected ? Colors.white : Colors.black,
          ),
          SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}
