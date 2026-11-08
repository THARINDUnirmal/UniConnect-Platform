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
  final String postpublicId;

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
    required this.postpublicId,
  });

  // From JSON
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      postCaption: json['postCaption'] ?? '',

      postAddUserId: json['postAddUserId'] ?? '',
      postAddUserName: json['postAddUserName'] ?? '',
      postAddUserPhotoUrl: json['postAddUserPhotoUrl'] ?? '',

      postAddedDate: json['postAddedDate'] is Timestamp
          ? (json['postAddedDate'] as Timestamp).toDate()
          : json['postAddedDate'] is DateTime
          ? json['postAddedDate']
          : DateTime.now(),

      postAddedTime: json['postAddedTime'] ?? '',

      postImageUrl: json['postImageUrl'] ?? '',
      postLikeCount: (json['postLikeCount'] as num?)?.toInt() ?? 0,
      postVisibility: json['postVisibility'] ?? 'Public',
      postpublicId: json['postpublicId'] ?? 'PublicId',
    );
  }

  // To JSON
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
      'postpublicId': postpublicId,
    };
  }

  // Copy With
  PostModel copyWith({
    String? id,
    String? postCaption,
    String? postAddUserId,
    String? postAddUserName,
    String? postAddUserPhotoUrl,
    DateTime? postAddedDate,
    String? postAddedTime,
    String? postImageUrl,
    int? postLikeCount,
    String? postVisibility,
  }) {
    return PostModel(
      id: id ?? this.id,
      postCaption: postCaption ?? this.postCaption,
      postAddUserId: postAddUserId ?? this.postAddUserId,
      postAddUserName: postAddUserName ?? this.postAddUserName,
      postAddUserPhotoUrl: postAddUserPhotoUrl ?? this.postAddUserPhotoUrl,
      postAddedDate: postAddedDate ?? this.postAddedDate,
      postAddedTime: postAddedTime ?? this.postAddedTime,
      postImageUrl: postImageUrl ?? this.postImageUrl,
      postLikeCount: postLikeCount ?? this.postLikeCount,
      postVisibility: postVisibility ?? this.postVisibility,
      postpublicId: postpublicId ?? this.postAddUserId,
    );
  }
}
