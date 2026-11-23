import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String chatId;
  final List<String> members;
  final String lastMessage;
  final String lastSenderId;
  final DateTime? lastMessageTime;
  final Map<String, int> unreadCounts;
  final Map<String, String> memberNames;
  final Map<String, String> memberPhotos;

  const ChatModel({
    required this.chatId,
    required this.members,
    this.lastMessage = '',
    this.lastSenderId = '',
    this.lastMessageTime,
    this.unreadCounts = const {},
    this.memberNames = const {},
    this.memberPhotos = const {},
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json['chatId'] ?? '',
      members: List<String>.from(json['members'] ?? []),
      lastMessage: json['lastMessage'] ?? '',
      lastSenderId: json['lastSenderId'] ?? '',
      lastMessageTime: json['lastMessageTime'] is Timestamp
          ? (json['lastMessageTime'] as Timestamp).toDate()
          : null,
      unreadCounts: (json['unreadCounts'] as Map<String, dynamic>? ?? {}).map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      memberNames: Map<String, String>.from(json['memberNames'] ?? {}),
      memberPhotos: Map<String, String>.from(json['memberPhotos'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chatId': chatId,
      'members': members,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageTime': lastMessageTime == null
          ? null
          : Timestamp.fromDate(lastMessageTime!),
      'unreadCounts': unreadCounts,
      'memberNames': memberNames,
      'memberPhotos': memberPhotos,
    };
  }
}
