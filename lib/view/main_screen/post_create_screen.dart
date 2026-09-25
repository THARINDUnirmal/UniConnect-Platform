import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PostCreateScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<PostCreateScreen> createState() => _PostCreateScreenState();
}

class _PostCreateScreenState extends State<PostCreateScreen> {
  bool isPost = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isPost ? "Create Post" : "Create Reel",
                      style: GoogleFonts.lobster(fontSize: 25),
                    ),
                    Container(
                      padding: EdgeInsets.all(10),
                      width: 150,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                isPost = true;
                              });
                            },
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 900),
                              width: isPost ? 80 : 50,
                              height: 30,
                              decoration: BoxDecoration(
                                color: isPost ? Colors.white : Colors.blue,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Center(
                                child: Text(
                                  "Post",
                                  style: TextStyle(
                                    fontSize: isPost ? 16 : 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                isPost = false;
                              });
                            },
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 900),
                              width: isPost ? 50 : 80,
                              height: 30,
                              decoration: BoxDecoration(
                                color: isPost ? Colors.blue : Colors.white,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Center(
                                child: Text(
                                  "Reels",
                                  style: TextStyle(
                                    fontSize: isPost ? 12 : 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
