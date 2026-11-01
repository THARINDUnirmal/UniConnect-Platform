import 'package:uniconnect_platform/models/job_model.dart';
import 'package:uniconnect_platform/models/post_model.dart';

class UserModel {
  final String userId;
  final String name;
  final String bio;
  final String userEmail;
  final String university;
  final String photoUrl;
  final bool isUserVerified;
  final String backgroundImageUrl;
  final int followersCount;
  final int followingCount;
  final int postCount;
  final List<PostModel> savedPost;
  final List<PostModel> userPost;
  final List<JobModel> savedJobs;
  final List<UserModel> userFriends;
  final DateTime accountCreateDate;

  UserModel({
    required this.userId,
    required this.name,
    required this.university,
    required this.photoUrl,
    required this.bio,
    required this.followersCount,
    required this.postCount,
    required this.followingCount,
    required this.savedPost,
    required this.userPost,
    required this.backgroundImageUrl,
    required this.userEmail,
    required this.savedJobs,
    required this.userFriends,
    required this.isUserVerified,
    required this.accountCreateDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      university: json['university'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      bio: json['bio'] ?? '',
      followersCount: json['followersCount'] ?? 0,
      postCount: json['postCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,

      savedPost: (json['savedPost'] as List<dynamic>? ?? [])
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      userPost: (json['userPost'] as List<dynamic>? ?? [])
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      backgroundImageUrl: json['backgroundImageUrl'] ?? '',
      userEmail: json['userEmail'] ?? '',

      savedJobs: (json['savedJobs'] as List<dynamic>? ?? [])
          .map((e) => JobModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      userFriends: (json['userFriends'] as List<dynamic>? ?? [])
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      isUserVerified: json['isUserVerified'] ?? false,

      accountCreateDate: json['accountCreateDate'] != null
          ? (json['accountCreateDate'] is DateTime
                ? json['accountCreateDate']
                : DateTime.parse(json['accountCreateDate']))
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'bio': bio,
      'userEmail': userEmail,
      'university': university,
      'photoUrl': photoUrl,
      'isUserVerified': isUserVerified,
      'backgroundImageUrl': backgroundImageUrl,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'postCount': postCount,

      'savedPost': savedPost.map((e) => e.toJson()).toList(),
      'userPost': userPost.map((e) => e.toJson()).toList(),
      'savedJobs': savedJobs.map((e) => e.toJson()).toList(),
      'userFriends': userFriends.map((e) => e.toJson()).toList(),

      'accountCreateDate': accountCreateDate.toIso8601String(),
    };
  }
}
