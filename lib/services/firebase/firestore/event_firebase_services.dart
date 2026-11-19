import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uniconnect_platform/models/event_model.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //save
  Future<void> createEvent(EventModel event) async {
    await _firestore.collection('events').add(event.toMap());
  }

  //get
  Stream<List<EventModel>> getUpcomingEvents() {
    return _firestore
        .collection('events')
        .where(
          'date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(
            DateTime(
              DateTime.now().year,
              DateTime.now().month,
              DateTime.now().day,
            ),
          ),
        )
        .orderBy('date')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return EventModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  //update
  Future<void> updateEvent(EventModel event) async {
    await _firestore
        .collection('events')
        .doc(event.eventId)
        .update(event.toMap());
  }

  //delete
  Future<void> deleteEvent(String eventId) async {
    await _firestore.collection('events').doc(eventId).delete();
  }
}
