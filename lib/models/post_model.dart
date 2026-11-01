import 'package:uniconnect_platform/models/user_model.dart';

class PostModel {
  final String id;
  final String postCaption;
  final UserModel postAddUserData;
  final DateTime postAddedDate;
  final String postAddedTime;
  final String postImageUrl;
  final int postLikeCount;

  PostModel({
    required this.id,
    required this.postCaption,
    required this.postAddUserData,
    required this.postAddedDate,
    required this.postAddedTime,
    required this.postImageUrl,
    required this.postLikeCount,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      postCaption: json['postCaption'] ?? '',
      postAddUserData: UserModel.fromJson(json['postAddUserData'] ?? {}),
      postAddedDate: json['postAddedDate'] != null
          ? DateTime.parse(json['postAddedDate'])
          : DateTime.now(),
      postAddedTime: json['postAddedTime'] ?? '',
      postImageUrl: json['postImageUrl'] ?? '',
      postLikeCount: json['postLikeCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postCaption': postCaption,
      'postAddUserData': postAddUserData.toJson(),
      'postAddedDate': postAddedDate.toIso8601String(),
      'postAddedTime': postAddedTime,
      'postImageUrl': postImageUrl,
      'postLikeCount': postLikeCount,
    };
  }
}
