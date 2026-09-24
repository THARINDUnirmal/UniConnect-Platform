import 'package:flutter/material.dart';

class ChatModel {
  final String message;
  final bool isMyMessage;
  final Color messageColor;

  new({
    required this.message,
    required this.isMyMessage,
    required this.messageColor,
  });
}
