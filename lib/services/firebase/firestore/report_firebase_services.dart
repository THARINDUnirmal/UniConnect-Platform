import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/report_model.dart';

class ReportFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'reports';

  // Save report
  Future<void> saveReport(ReportModel report) async {
    try {
      final docRef = _firestore.collection(_collection).doc();

      final reportData = report.toJson();

      reportData['reportId'] = docRef.id;
      reportData['reportedDate'] = FieldValue.serverTimestamp();

      await docRef.set(reportData);

      print('Report successfully submitted: ${docRef.id}');
    } catch (e) {
      print('Report submission error: $e');
      rethrow;
    }
  }

  // Get all reports
  Future<List<ReportModel>> getAllReports() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('reportedDate', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return ReportModel.fromJson(doc.data());
      }).toList();
    } catch (e) {
      print('Get reports error: $e');
      rethrow;
    }
  }

  // Get reports for a particular post
  Future<List<ReportModel>> getReportsByPostId(String postId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('reportedPostId', isEqualTo: postId)
          .get();

      return snapshot.docs.map((doc) {
        return ReportModel.fromJson(doc.data());
      }).toList();
    } catch (e) {
      print('Get post reports error: $e');
      rethrow;
    }
  }

  // Get reports submitted by a particular user
  Future<List<ReportModel>> getReportsByUserId(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('reportedByUserId', isEqualTo: userId)
          .get();

      return snapshot.docs.map((doc) {
        return ReportModel.fromJson(doc.data());
      }).toList();
    } catch (e) {
      print('Get user reports error: $e');
      rethrow;
    }
  }
}
