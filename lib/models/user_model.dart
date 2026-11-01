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
  });

  factory UserModel.foromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json["UserId"],
      name: json["name"],
      university: json["university"],
      photoUrl: json["photoUrl"],
      bio: json["bio"],
      followersCount: json["followersCount"],
      postCount: json["postCount"],
      followingCount: json["followingCount"],
      savedPost: json["savedPost"],
      userPost: json["userPost"],
      backgroundImageUrl: json["backgroundImageUrl"],
      userEmail: json["userEmail"],
      savedJobs: json["savedJobs"],
      userFriends: json["userFriends"],
      isUserVerified: json["isUserVerified"],
    );
  }

  Map<String, dynamic> toJson() {
    return {};
  }
}
