import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/user_model.dart';

class FirestoreServices {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> storeUserData({required UserModel userData}) async {
    try {} catch (error) {}
  }
}
