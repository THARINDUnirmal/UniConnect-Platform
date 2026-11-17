import 'package:uniconnect_platform/models/user_model.dart';

class EventModel {
  final String id;
  final String eventName;
  final String eventDescription;
  final UserModel eventAddUserData;
  final DateTime eventAddedDate;
  final String eventAddedTime;
  final String eventImageUrl;
  final int eventSavedCount;

  EventModel({
    required this.id,
    required this.eventName,
    required this.eventDescription,
    required this.eventAddUserData,
    required this.eventAddedDate,
    required this.eventAddedTime,
    required this.eventImageUrl,
    required this.eventSavedCount,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] ?? '',
      eventName: json['eventName'] ?? '',
      eventDescription: json['eventDescription'] ?? '',

      eventAddUserData: UserModel.fromJson(json['eventAddUserData'] ?? {}),

      eventAddedDate: json['eventAddedDate'] != null
          ? DateTime.parse(json['eventAddedDate'])
          : DateTime.now(),

      eventAddedTime: json['eventAddedTime'] ?? '',
      eventImageUrl: json['eventImageUrl'] ?? '',
      eventSavedCount: json['eventSavedCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventName': eventName,
      'eventDescription': eventDescription,
      'eventAddUserData': eventAddUserData.toJson(),
      'eventAddedDate': eventAddedDate.toIso8601String(),
      'eventAddedTime': eventAddedTime,
      'eventImageUrl': eventImageUrl,
      'eventSavedCount': eventSavedCount,
    };
  }
}
