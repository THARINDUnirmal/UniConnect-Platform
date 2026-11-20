import 'package:flutter/material.dart';

class Singlechat extends StatelessWidget {
  final String name;
  final bool isUser;
  const Singlechat({super.key, required this.name, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name,
          style: TextStyle(color: isUser ? Colors.blue : Colors.red),
        ),
      ),
    );
  }
}
