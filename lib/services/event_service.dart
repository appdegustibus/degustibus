import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event.dart';

class EventService {
  EventService._();

  static final EventService instance = EventService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _eventsCollection {
    return _firestore.collection('events');
  }

  Future<void> createEvent(Event event) async {
    await _eventsCollection.doc(event.code).set(event.toFirestore());
  }

  Future<Event?> getEvent(String eventCode) async {
    final document = await _eventsCollection.doc(eventCode).get();

    if (!document.exists) {
      return null;
    }

    return Event.fromFirestore(document);
  }

  Stream<Event?> watchEvent(String eventCode) {
    return _eventsCollection.doc(eventCode).snapshots().map((document) {
      if (!document.exists) {
        return null;
      }

      return Event.fromFirestore(document);
    });
  }

  Stream<List<Event>> watchEvents() {
    return _eventsCollection
        .orderBy('dateTime')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(Event.fromFirestore)
          .toList(growable: false);
    });
  }

  Future<void> updateEvent(Event event) async {
    await _eventsCollection.doc(event.code).update({
      'name': event.name,
      'location': event.location,
      'organizer': event.organizer,
      'description': event.description,
      'dateTime': Timestamp.fromDate(event.dateTime),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteEvent(String eventCode) async {
    await _eventsCollection.doc(eventCode).delete();
  }
}