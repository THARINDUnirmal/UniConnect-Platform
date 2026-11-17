import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String eventId;
  final String eventTitle;
  final String eventDescription;
  final String eventImageUrl;
  final String eventVenue;
  final DateTime eventDate;
  final DateTime eventStartTime;
  final DateTime eventEndTime;
  final String eventOrganizer;
  final List<String> eventSpecialGuest;
  final DateTime eventCreatedAt;

  EventModel({
    required this.eventId,
    required this.eventTitle,
    required this.eventDescription,
    required this.eventOrganizer,
    required this.eventVenue,
    required this.eventDate,
    required this.eventStartTime,
    required this.eventEndTime,
    this.eventSpecialGuest = const [],
    required this.eventCreatedAt,
    required this.eventImageUrl,
  });

  //event model into firebase
  Map<String, dynamic> toMap() {
    return {
      'title': eventTitle,
      'description': eventDescription,
      'organizer': eventOrganizer,
      'venue': eventVenue,
      'date': eventDate,
      'startTime': Timestamp.fromDate(eventStartTime),
      'endTime': Timestamp.fromDate(eventEndTime),
      'specialGuest': eventSpecialGuest,
      'createdAt': Timestamp.fromDate(eventCreatedAt),
      'imageUrl': eventImageUrl,
    };
  }

  //event model get from firebase
  factory EventModel.fromMap(Map<String, dynamic> map, String documentId) {
    return EventModel(
      eventId: documentId,
      eventTitle: map['ttitle'] ?? '',
      eventDescription: map['description'] ?? '',
      eventOrganizer: map['organizer'] ?? '',
      eventVenue: map['venue'] ?? '',
      eventDate: map['date'] ?? '',
      eventStartTime: (map['startTime'] as Timestamp).toDate(),
      eventEndTime: (map['endTime'] as Timestamp).toDate(),
      eventCreatedAt: (map['createdAt'] as Timestamp).toDate(),
      eventImageUrl: map['imageUrl'] ?? '',
      eventSpecialGuest: List<String>.from(map['spesialGuest'] ?? []),
    );
  }
}
