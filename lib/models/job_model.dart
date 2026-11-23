import 'package:uniconnect_platform/models/user_model.dart';

class JobModel {
  final String id;
  final String jobName;
  final String jobDescription;
  final String companyName;
  final String jobLocation;
  final String jobSalary;
  final String jobType;
  final String jobApplyUrl;
  final UserModel jobAddUserData;
  final String jobAddedUserId;
  final DateTime jobAddedDate;
  final String jobAddedTime;
  final String jobImageUrl;
  final int jobSavedCount;

  JobModel({
    required this.id,
    required this.jobName,
    required this.jobDescription,
    required this.companyName,
    required this.jobLocation,
    required this.jobSalary,
    required this.jobType,
    required this.jobApplyUrl,
    required this.jobAddUserData,
    required this.jobAddedUserId,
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
      companyName: json['companyName'] ?? '',
      jobLocation: json['jobLocation'] ?? '',
      jobSalary: json['jobSalary'] ?? '',
      jobType: json['jobType'] ?? 'Full-time',
      jobApplyUrl: json['jobApplyUrl'] ?? '',
      jobAddUserData: UserModel.fromJson(json['jobAddUserData'] ?? {}),
      jobAddedUserId: json['jobAddedUserId'] ?? '',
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
      'companyName': companyName,
      'jobLocation': jobLocation,
      'jobSalary': jobSalary,
      'jobType': jobType,
      'jobApplyUrl': jobApplyUrl,
      'jobAddUserData': jobAddUserData.toJson(),
      'jobAddedUserId': jobAddedUserId,
      'jobAddedDate': jobAddedDate.toIso8601String(),
      'jobAddedTime': jobAddedTime,
      'jobImageUrl': jobImageUrl,
      'jobSavedCount': jobSavedCount,
    };
  }
}
