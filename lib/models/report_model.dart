import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/post_model.dart';

class ReportModel {
  final String reportId;
  final String reportedPostId;
  final PostModel reportedPost;
  final String reportedUserId;
  final String reportedByUserId;
  final String reportReason;
  final Timestamp? reportedDate;
  final String reportedTime;

  ReportModel({
    required this.reportId,
    required this.reportedPostId,
    required this.reportedPost,
    required this.reportedUserId,
    required this.reportedByUserId,
    required this.reportReason,
    this.reportedDate,
    required this.reportedTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'reportId': reportId,
      'reportedPostId': reportedPostId,
      'reportedPost': reportedPost.toJson(),
      'reportedUserId': reportedUserId,
      'reportedByUserId': reportedByUserId,
      'reportReason': reportReason,
      'reportedDate': reportedDate,
      'reportedTime': reportedTime,
    };
  }

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      reportId: json['reportId'] ?? '',
      reportedPostId: json['reportedPostId'] ?? '',
      reportedPost: PostModel.fromJson(
        Map<String, dynamic>.from(json['reportedPost'] ?? {}),
      ),
      reportedUserId: json['reportedUserId'] ?? '',
      reportedByUserId: json['reportedByUserId'] ?? '',
      reportReason: json['reportReason'] ?? '',
      reportedDate: json['reportedDate'] as Timestamp?,
      reportedTime: json['reportedTime'] ?? '',
    );
  }
}
