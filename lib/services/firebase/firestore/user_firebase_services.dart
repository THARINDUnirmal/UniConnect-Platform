import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/user_model.dart';

class UserFirebaseServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'users';

  // save user
  Future<void> saveUser(UserModel user) async {
    await _firestore.collection(_collection).doc(user.userId).set({
      ...user.toJson(),
      'nameSearch': user.name.trim().toLowerCase(),
      'accountCreateDate': FieldValue.serverTimestamp(),
    });
  }

  // get user
  Future<UserModel?> getUser(String userId) async {
    final doc = await _firestore.collection(_collection).doc(userId).get();

    if (doc.exists && doc.data() != null) {
      return UserModel.fromJson({...doc.data()!, 'userId': doc.id});
    }

    return null;
  }

  // delete user
  Future<void> deleteUser(String userId) async {
    await _firestore.collection(_collection).doc(userId).delete();
  }

  // update user
  Future<void> updateUser(
    String userId,
    Map<String, dynamic> updatedData,
  ) async {
    final Map<String, dynamic> data = Map<String, dynamic>.from(updatedData);
    if (data.containsKey('name')) {
      final String updatedName = (data['name'] ?? '').toString();

      data['nameSearch'] = updatedName.trim().toLowerCase();
    }

    await _firestore.collection(_collection).doc(userId).update(data);
  }

  // PREFIX SEARCH USERS
  Future<List<UserModel>> searchUsers(String searchText) async {
    try {
      final String searchName = searchText.trim().toLowerCase();

      if (searchName.isEmpty) {
        return [];
      }

      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('nameSearch')
          .startAt([searchName])
          .endAt(['$searchName\uf8ff'])
          .limit(10)
          .get();

      final List<UserModel> results = snapshot.docs.map((doc) {
        return UserModel.fromJson({...doc.data(), 'userId': doc.id});
      }).toList();

      return results;
    } catch (e) {
      print('Error searching users: $e');
      rethrow;
    }
  }

  // MIGRATE EXISTING USERS
  // Future<void> migrateExistingUsersNameSearch() async {
  //   try {
  //     final snapshot = await _firestore.collection(_collection).get();

  //     for (int i = 0; i < snapshot.docs.length; i += 500) {
  //       final batch = _firestore.batch();

  //       final int end = (i + 500 < snapshot.docs.length)
  //           ? i + 500
  //           : snapshot.docs.length;

  //       for (int j = i; j < end; j++) {
  //         final doc = snapshot.docs[j];

  //         final String name = (doc.data()['name'] ?? '').toString();

  //         batch.update(doc.reference, {
  //           'nameSearch': name.trim().toLowerCase(),
  //         });
  //       }

  //       await batch.commit();
  //     }

  //     print('Existing users migration completed!');
  //   } catch (e) {
  //     print('Migration error: $e');
  //     rethrow;
  //   }
  // }
}
