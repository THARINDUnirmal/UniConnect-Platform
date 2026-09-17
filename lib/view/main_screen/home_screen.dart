import 'package:flutter/material.dart';
import 'package:uniconnect_platform/view/onboarding_screens/splash_screen.dart';
import 'package:uniconnect_platform/widgets/post_widget.dart';

class HomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool selected = false;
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
                          width: width * 0.8,
                          height: height * 0.1,
                          child: Transform.translate(
                            offset: Offset(-75, -15),
                            child: Image.asset(
                              "assets/images/uni connect text.png",
                              width: width * 0.8,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Icon(Icons.notifications_none_outlined, size: 25),
                      ],
                    ),

                    Container(
                      margin: EdgeInsets.only(top: 60),
                      child: TextField(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                          hintText: "Search Profile",
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                PostWidget(
                  image: "https://images.unsplash.com/photo-1623631484725-fef26b75b402?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fGNhbXB1c3xlbnwwfHwwfHx8MA%3D%3D",
                  postCaption: "Nsbm Green University 💚\n#NSBM #Post #Viral",
                  postLike: 100,
                  userName: "Tharindu",
                ),
                PostWidget(
                  image: "https://images.unsplash.com/photo-1606761568499-6d2451b23c66?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Y2FtcHVzfGVufDB8fDB8fHww",
                  postCaption: "Nsbm Green University 💚\n#NSBM #Post #Viral",
                  postLike: 88,
                  userName: "Kuslya",
                ),
                PostWidget(
                  image: "https://images.unsplash.com/photo-1576495199011-eb94736d05d6?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8Y2FtcHVzfGVufDB8fDB8fHww",
                  postCaption: "Nsbm Green University 💚\n#NSBM #Post #Viral",
                  postLike: 10,
                  userName: "Buddhima",
                ),
                PostWidget(
                  image: "https://images.unsplash.com/photo-1577985043696-8bd54d9f093f?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fGNhbXB1c3xlbnwwfHwwfHx8MA%3D%3D",
                  postCaption: "Nsbm Green University 💚\n#NSBM #Post #Viral",
                  postLike: 90,
                  userName: "Ruby",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
