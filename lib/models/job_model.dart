import 'package:uniconnect_platform/models/user_model.dart';

class JobModel {
  final String id;
  final String jobName;
  final String jobDescription;
  final UserModel jobAddUserData;
  final DateTime jobAddedDate;
  final String jobAddedTime;
  final String jobImageUrl;
  final int jobSavedCount;

  JobModel({
    required this.id,
    required this.jobName,
    required this.jobDescription,
    required this.jobAddUserData,
    required this.jobAddedDate,
    required this.jobAddedTime,
    required this.jobImageUrl,
    required this.jobSavedCount,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id'] ?? '',
      jobName: json['jobName'] ?? '',
      jobDescription: json['jobDescription'] ?? '',

      jobAddUserData: UserModel.fromJson(json['jobAddUserData'] ?? {}),

      jobAddedDate: json['jobAddedDate'] != null
          ? DateTime.parse(json['jobAddedDate'])
          : DateTime.now(),

      jobAddedTime: json['jobAddedTime'] ?? '',
      jobImageUrl: json['jobImageUrl'] ?? '',
      jobSavedCount: json['jobSavedCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobName': jobName,
      'jobDescription': jobDescription,
      'jobAddUserData': jobAddUserData.toJson(),
      'jobAddedDate': jobAddedDate.toIso8601String(),
      'jobAddedTime': jobAddedTime,
      'jobImageUrl': jobImageUrl,
      'jobSavedCount': jobSavedCount,
    };
  }
}
