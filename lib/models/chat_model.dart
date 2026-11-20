import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  String? id;
  String? senderId;
  String? receiverId;
  String? message;
  DateTime? timestamp;

  ChatModel({
    this.id,
    this.senderId,
    this.receiverId,
    this.message,
    this.timestamp,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      message: json['message'],
      timestamp: json['timestamp'] != null
          ? (json['timestamp'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'timestamp': timestamp != null ? Timestamp.fromDate(timestamp!) : null,
    };
  }
}
