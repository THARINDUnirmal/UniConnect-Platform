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
  final String createdByUid;
  final String createdByName;

  const EventModel({
    required this.eventId,
    required this.eventTitle,
    required this.eventDescription,
    required this.eventImageUrl,
    required this.eventVenue,
    required this.eventDate,
    required this.eventStartTime,
    required this.eventEndTime,
    required this.eventOrganizer,
    this.eventSpecialGuest = const [],
    required this.eventCreatedAt,
    required this.createdByUid,
    required this.createdByName,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': eventTitle,
      'description': eventDescription,
      'imageUrl': eventImageUrl,
      'venue': eventVenue,
      'date': Timestamp.fromDate(eventDate),
      'startTime': Timestamp.fromDate(eventStartTime),
      'endTime': Timestamp.fromDate(eventEndTime),
      'organizer': eventOrganizer,
      'specialGuest': eventSpecialGuest,
      'createdAt': Timestamp.fromDate(eventCreatedAt),
      'createdByUid': createdByUid,
      'createdByName': createdByName,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map, String documentId) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return EventModel(
      eventId: documentId,
      eventTitle: map['title'] ?? map['ttitle'] ?? '',
      eventDescription: map['description'] ?? '',
      eventImageUrl: map['imageUrl'] ?? '',
      eventVenue: map['venue'] ?? '',
      eventDate: parseDate(map['date']),
      eventStartTime: parseDate(map['startTime']),
      eventEndTime: parseDate(map['endTime']),
      eventOrganizer: map['organizer'] ?? '',
      eventSpecialGuest: List<String>.from(
        map['specialGuest'] ?? map['spesialGuest'] ?? [],
      ),
      eventCreatedAt: parseDate(map['createdAt']),
      createdByUid: map['createdByUid'] ?? '',
      createdByName: map['createdByName'] ?? '',
    );
  }

  EventModel copyWith({
    String? eventId,
    String? eventTitle,
    String? eventDescription,
    String? eventImageUrl,
    String? eventVenue,
    DateTime? eventDate,
    DateTime? eventStartTime,
    DateTime? eventEndTime,
    String? eventOrganizer,
    List<String>? eventSpecialGuest,
    DateTime? eventCreatedAt,
    String? createdByUid,
    String? createdByName,
  }) {
    return EventModel(
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      eventDescription: eventDescription ?? this.eventDescription,
      eventImageUrl: eventImageUrl ?? this.eventImageUrl,
      eventVenue: eventVenue ?? this.eventVenue,
      eventDate: eventDate ?? this.eventDate,
      eventStartTime: eventStartTime ?? this.eventStartTime,
      eventEndTime: eventEndTime ?? this.eventEndTime,
      eventOrganizer: eventOrganizer ?? this.eventOrganizer,
      eventSpecialGuest: eventSpecialGuest ?? this.eventSpecialGuest,
      eventCreatedAt: eventCreatedAt ?? this.eventCreatedAt,
      createdByUid: createdByUid ?? this.createdByUid,
      createdByName: createdByName ?? this.createdByName,
    );
  }
}
