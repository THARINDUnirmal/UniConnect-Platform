import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uniconnect_platform/models/event_model.dart';

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  User? get currentUser => _auth.currentUser;

  // Anyone logged in can create an event.
  bool get canCreate => currentUser != null;

  // Only the user who created the event can manage it.
  bool isOwner(EventModel event) {
    return currentUser != null &&
        event.createdByUid.isNotEmpty &&
        event.createdByUid == currentUser!.uid;
  }

  bool canEdit(EventModel event) => isOwner(event);

  bool canDelete(EventModel event) => isOwner(event);

  // CREATE EVENT
  Future<String> createEvent(EventModel event) async {
    final user = currentUser;

    if (user == null) {
      throw Exception('Please log in to create an event.');
    }

    final doc = _events.doc();

    final newEvent = event.copyWith(
      eventId: doc.id,
      createdByUid: user.uid,
      createdByName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!
          : (user.email ?? 'User'),
      eventCreatedAt: DateTime.now(),
    );

    await doc.set(newEvent.toMap());

    return doc.id;
  }

  // GET ALL EVENTS
  Stream<List<EventModel>> getAllEvents() {
    return _events.snapshots().map((snapshot) {
      final events = snapshot.docs.map((doc) {
        return EventModel.fromMap(doc.data(), doc.id);
      }).toList();

      events.sort((a, b) => a.eventStartTime.compareTo(b.eventStartTime));

      return events;
    });
  }

  // GET UPCOMING EVENTS
  Stream<List<EventModel>> getUpcomingEvents() {
    return getAllEvents();
  }

  // SEARCH EVENTS BY TITLE
  Stream<List<EventModel>> searchEvents(String query) {
    final searchText = query.trim().toLowerCase();

    return getAllEvents().map((events) {
      if (searchText.isEmpty) return events;

      return events.where((event) {
        return event.eventTitle.toLowerCase().contains(searchText);
      }).toList();
    });
  }

  // UPDATE EVENT
  Future<void> updateEvent(EventModel event) async {
    final user = currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final docRef = _events.doc(event.eventId);
    final doc = await docRef.get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('Event not found.');
    }

    final existingEvent = EventModel.fromMap(doc.data()!, doc.id);

    if (!isOwner(existingEvent)) {
      throw Exception('You can only edit events you created.');
    }

    // Only event information is updated.
    // The creator UID/name and created date remain unchanged.
    await docRef.update({
      'title': event.eventTitle,
      'description': event.eventDescription,
      'imageUrl': event.eventImageUrl,
      'venue': event.eventVenue,
      'date': Timestamp.fromDate(event.eventDate),
      'startTime': Timestamp.fromDate(event.eventStartTime),
      'endTime': Timestamp.fromDate(event.eventEndTime),
      'organizer': event.eventOrganizer,
      'specialGuest': event.eventSpecialGuest,
    });
  }

  // DELETE EVENT
  Future<void> deleteEvent(String eventId) async {
    final user = currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final docRef = _events.doc(eventId);
    final doc = await docRef.get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('Event not found.');
    }

    final event = EventModel.fromMap(doc.data()!, doc.id);

    if (!isOwner(event)) {
      throw Exception('You can only delete events you created.');
    }

    await docRef.delete();
  }

  // GET SINGLE EVENT
  Future<EventModel?> getEventById(String eventId) async {
    final doc = await _events.doc(eventId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return EventModel.fromMap(doc.data()!, doc.id);
  }
}
