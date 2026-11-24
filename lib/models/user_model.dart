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
  final bool isDisabled;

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
    this.isDisabled = false,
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

  // NAME SEARCH
  String get nameSearch => name.trim().toLowerCase();

  // CONVERT FIRESTORE JSON TO USER MODEL
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: (json['userId'] ?? '').toString(),

      name: (json['name'] ?? '').toString(),

      bio: (json['bio'] ?? '').toString(),

      userEmail: (json['userEmail'] ?? '').toString(),

      university: (json['university'] ?? '').toString(),
      isDisabled: json['isDisabled'] == true,

      faculty: (json['faculty'] ?? '').toString(),

      photoUrl: (json['photoUrl'] ?? '').toString(),

      isUserVerified: json['isUserVerified'] == true,

      backgroundImageUrl: (json['backgroundImageUrl'] ?? '').toString(),

      followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,

      followingCount: (json['followingCount'] as num?)?.toInt() ?? 0,

      postCount: (json['postCount'] as num?)?.toInt() ?? 0,

      savedPost: (json['savedPost'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => PostModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      savedJobs: (json['savedJobs'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => JobModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      userFriends: (json['userFriends'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      followers: (json['followers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),

      following: (json['following'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),

      accountCreateDate: _parseDate(json['accountCreateDate']),

      linkedinUrl: (json['linkedinUrl'] ?? '').toString(),

      githubUrl: (json['githubUrl'] ?? '').toString(),
    );
  }

  // PARSE FIRESTORE DATE
  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.now();
  }

  // CONVERT USER MODEL TO FIRESTORE JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'nameSearch': nameSearch,
      'bio': bio,
      'isDisabled': isDisabled,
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
