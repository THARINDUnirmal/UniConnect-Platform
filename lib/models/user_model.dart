import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/job_model.dart';
import 'package:uniconnect_platform/models/post_model.dart';

class UserModel {
  final String userId;
  final String name;
  final String bio;
  final String userEmail;
  final String university;
  final String faculty;
  final String photoUrl;
  final bool isUserVerified;
  final String backgroundImageUrl;
  final int followersCount;
  final int followingCount;
  final int postCount;
  final List<PostModel> savedPost;
  final List<JobModel> savedJobs;
  final List<UserModel> userFriends;
  final List<String> followers;
  final List<String> following;
  final DateTime accountCreateDate;

  // Social profile fields
  final String linkedinUrl;
  final String githubUrl;

  UserModel({
    required this.userId,
    required this.name,
    required this.university,
    this.faculty = '',
    required this.photoUrl,
    required this.bio,
    required this.followersCount,
    required this.postCount,
    required this.followingCount,
    required this.savedPost,
    required this.backgroundImageUrl,
    required this.userEmail,
    required this.savedJobs,
    required this.userFriends,
    this.followers = const [],
    this.following = const [],
    required this.isUserVerified,
    required this.accountCreateDate,
    this.linkedinUrl = '',
    this.githubUrl = '',
  });

  String get nameSearch => name.trim().toLowerCase();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      university: json['university'] ?? '',
      faculty: json['faculty'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      bio: json['bio'] ?? '',
      followersCount: json['followersCount'] ?? 0,
      postCount: json['postCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,

      savedPost: (json['savedPost'] as List<dynamic>? ?? [])
          .map((e) => PostModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      backgroundImageUrl: json['backgroundImageUrl'] ?? '',
      userEmail: json['userEmail'] ?? '',

      savedJobs: (json['savedJobs'] as List<dynamic>? ?? [])
          .map((e) => JobModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      userFriends: (json['userFriends'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      followers: List<String>.from(json['followers'] ?? const []),
      following: List<String>.from(json['following'] ?? const []),

      isUserVerified: json['isUserVerified'] ?? false,

      accountCreateDate: json['accountCreateDate'] is Timestamp
          ? (json['accountCreateDate'] as Timestamp).toDate()
          : DateTime.now(),

      linkedinUrl: json['linkedinUrl'] ?? '',
      githubUrl: json['githubUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'nameSearch': nameSearch,
      'bio': bio,
      'userEmail': userEmail,
      'university': university,
      'faculty': faculty,
      'photoUrl': photoUrl,
      'isUserVerified': isUserVerified,
      'backgroundImageUrl': backgroundImageUrl,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'postCount': postCount,
      'savedPost': savedPost.map((e) => e.toJson()).toList(),
      'savedJobs': savedJobs.map((e) => e.toJson()).toList(),
      'userFriends': userFriends.map((e) => e.toJson()).toList(),
      'followers': followers,
      'following': following,
      'accountCreateDate': Timestamp.fromDate(accountCreateDate),
      'linkedinUrl': linkedinUrl,
      'githubUrl': githubUrl,
    };
  }
}
