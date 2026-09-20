import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class PostWidget extends StatefulWidget {
  final String image;
  final String userName;
  final String postCaption;
  final int postLike;

  const new({
    super.key,
    required this.image,
    required this.userName,
    required this.postCaption,
    required this.postLike,
  });

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      width: double.infinity,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 242, 240, 240),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundImage: NetworkImage(
                  "https://images.unsplash.com/photo-1513258496099-48168024aec0?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTh8fHN0dWRlbnR8ZW58MHx8MHx8fDA%3D",
                ),
              ),
              SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.userName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 13),
                      Text(
                        "Follows +",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "User Name",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Icon(Icons.more_vert),
            ],
          ),
          SizedBox(height: 20),
          Text(
            maxLines: 2,
            widget.postCaption,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
          ),
          SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(15),
            child: Image.network(widget.image),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  // if (selected == true) {
                  //   setState(() {
                  //     selected = false;
                  //   });
                  // } else {
                  //   setState(() {
                  //     selected = true;
                  //   });
                  // }
                },
                child: Row(
                  children: [
                    Icon(Icons.favorite, size: 20, color: Colors.red),
                    SizedBox(width: 5),
                    Text("${widget.postLike}"),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  bottomSheet(context);
                },
                child: Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/message-circle.svg",
                      width: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      "Comment",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Icon(Icons.share, size: 20),
                  SizedBox(width: 10),
                  Text(
                    "Share",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Icon(Icons.bookmark_add_outlined),
            ],
          ),
          SizedBox(height: 10),
        ],
      ),
    );
  }
}

void bottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) {
      return Container(
        width: double.infinity,
        height: 500,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 20),
            Text(
              "Comments",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    },
  );
}
