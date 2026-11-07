import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String postCaption;
  final String postAddUserId;
  final String postAddUserName;
  final String postAddUserPhotoUrl;
  final DateTime postAddedDate;
  final String postAddedTime;
  final String postImageUrl;
  final int postLikeCount;
  final String postVisibility;

  PostModel({
    required this.id,
    required this.postCaption,
    required this.postAddUserId,
    required this.postAddUserName,
    required this.postAddUserPhotoUrl,
    required this.postAddedDate,
    required this.postAddedTime,
    required this.postImageUrl,
    required this.postLikeCount,
    required this.postVisibility,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      postCaption: json['postCaption'] ?? '',

      postAddUserId: json['postAddUserId'] ?? '',
      postAddUserName: json['postAddUserName'] ?? '',
      postAddUserPhotoUrl: json['postAddUserPhotoUrl'] ?? '',

      postAddedDate: json['postAddedDate'] is Timestamp
          ? (json['postAddedDate'] as Timestamp).toDate()
          : DateTime.now(),

      postAddedTime: json['postAddedTime'] ?? '',
      postImageUrl: json['postImageUrl'] ?? '',
      postLikeCount: json['postLikeCount'] ?? 0,
      postVisibility: json['postVisibility'] ?? "Public",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postCaption': postCaption,

      'postAddUserId': postAddUserId,
      'postAddUserName': postAddUserName,
      'postAddUserPhotoUrl': postAddUserPhotoUrl,

      'postAddedDate': Timestamp.fromDate(postAddedDate),

      'postAddedTime': postAddedTime,
      'postImageUrl': postImageUrl,
      'postLikeCount': postLikeCount,
      'postVisibility': postVisibility,
    };
  }
}
