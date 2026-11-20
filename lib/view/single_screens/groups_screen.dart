import 'package:flutter/material.dart';
import 'package:uniconnect_platform/view/message/single_chat.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});
  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  int selectedTab = 0;

  final List<Map<String, String>> chats = [
    {"name": "Kusalya", "message": "hey are u comming", "date": "10:30 AM"},
    {"name": "Tharindu", "message": "see u tomorrow", "date": "Yesterday"},
    {"name": "Buddhima", "message": "can you call me later", "date": "Monday"},
  ];
  final List<Map<String, String>> groups = [
    {
      "name": "Software Engineering",
      "message": "Assignment discussion",
      "date": "10:45 AM",
    },
    {
      "name": "Flutter Group",
      "message": "Assignment discussion",
      "date": "10:45 AM",
    },
    {
      "name": "NSBM 25.1",
      "message": "Assignment discussion",
      "date": "10:45 AM",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final currentList = selectedTab == 0 ? chats : groups;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Messages"),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search, size: 20, color: Colors.green),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Container(
              height: 35,
              width: 210,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedTab = 0;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: selectedTab == 0
                              ? Colors.lightBlue.shade100
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          "Chats",
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedTab = 1;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: selectedTab == 1
                              ? Colors.lightBlue.shade100
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          "Groups",
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: currentList.length,
                itemBuilder: (context, index) {
                  final item = currentList[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Singlechat(
                            name: item["name"].toString(),
                            isUser: false,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        border: const Border(
                          bottom: BorderSide(color: Colors.black, width: 1),
                        ),
                      ),
                      child: Stack(
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 27,
                                child: Icon(Icons.person, size: 28),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item["name"]!,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      item["message"]!,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w100,
                                        color: Colors.black45,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                item["date"]!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w100,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                          if (selectedTab == 0)
                            Positioned(
                              bottom: 1,
                              left: 38,
                              child: Container(
                                width: 13,
                                height: 13,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color.fromARGB(255, 101, 235, 105),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
