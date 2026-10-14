import 'package:flutter/material.dart';

class UserModel {
  final String uid;
  final String name;
  final String university;
  final String photoUrl;

  UserModel({
    required this.uid,
    required this.name,
    required this.university,
    required this.photoUrl,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      university: data['university'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'university': university, 'photoUrl': photoUrl};
  }
}
