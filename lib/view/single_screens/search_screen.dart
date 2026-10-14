import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:uniconnect_platform/utils/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Search",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        enabled: true,
                        autofocus: true,
                        style: TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xfff5f6f8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(100),
                            borderSide: BorderSide.none,
                          ),
                          hintText: "Search Profile",
                          prefixIcon: Icon(Icons.search, color: Colors.black38),
                        ),
                      ),
                    ),
                    SizedBox(width: 20),
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: AppColors.appLightGreenColor,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.search,
                          size: 25,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              //----- Recomend people ------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Recent",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(
                    width: 100,
                    height: 40,
                    child: Center(
                      child: Text(
                        "See All  >",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              userCard(),
              userCard(),
              userCard(),
              userCard(),
              userCard(),
              SizedBox(height: 20),

              // ------  People you may know --------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "People You May Know",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(
                    width: 100,
                    height: 40,
                    child: Center(
                      child: Text(
                        "See All  >",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    friendCard(),
                    friendCard(),
                    friendCard(),
                    friendCard(),
                    friendCard(),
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

// --------  Recommend people function --------
Widget userCard() {
  return Container(
    margin: EdgeInsets.only(bottom: 15),
    width: double.infinity,
    child: Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundImage: NetworkImage(
            "https://www.bing.com/th/id/OIP.GHVz4960EAe3nyAJXVXg4gHaHa?w=193&h=193&c=8&rs=1&qlt=90&o=6&dpr=1.3&pid=ImgAns&rm=2",
          ),
        ),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tharindu Nirmal",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              "University Of Colombo",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        Spacer(),
        Container(
          width: 100,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              colors: [Colors.green, Colors.lightGreenAccent],
            ),
          ),
          child: Center(
            child: Text(
              "Follow",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// --------  May Know people function --------

Widget friendCard() {
  return Container(
    margin: EdgeInsets.only(right: 15),
    width: 150,

    padding: EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [BoxShadow(blurRadius: 7, color: Colors.black26)],
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundImage: NetworkImage(
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSjDCTpWdyqoKbqcT5b5BEWca3Sd5X2QlGORRRjANrnfQ&s=10",
          ),
        ),
        SizedBox(height: 8),
        SizedBox(
          width: 100,
          child: Text(
            overflow: TextOverflow.ellipsis,
            "Tharindu Nirmalcccccccccccccccccccccccccccccccccccccccccc",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 3),
        Text(
          textAlign: TextAlign.center,
          "Colombo University",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.black45,
          ),
        ),
        SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: Colors.greenAccent.withOpacity(0.4),
          ),
          width: double.infinity,
          height: 25,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(Icons.person_add_alt), Text("   Friend")],
          ),
        ),
      ],
    ),
  );
}
