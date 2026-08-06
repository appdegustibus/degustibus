import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/guest.dart';

class GuestService {
  GuestService._();

  static final GuestService instance = GuestService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _guestsCollection(
    String eventCode,
  ) {
    final normalizedCode = eventCode.trim().toUpperCase();

    if (normalizedCode.isEmpty) {
      throw ArgumentError(
        'Il codice evento non può essere vuoto.',
      );
    }

    return _firestore
        .collection('events')
        .doc(normalizedCode)
        .collection('guests');
  }

  Future<String> createGuest({
    required String eventCode,
    required Guest guest,
  }) async {
    final document = await _guestsCollection(eventCode).add(
      guest.toFirestore(),
    );

    return document.id;
  }

  Future<Guest?> getGuest({
    required String eventCode,
    required String guestId,
  }) async {
    final normalizedGuestId = guestId.trim();

    if (normalizedGuestId.isEmpty) {
      return null;
    }

    final document = await _guestsCollection(eventCode)
        .doc(normalizedGuestId)
        .get();

    if (!document.exists) {
      return null;
    }

    return Guest.fromFirestore(document);
  }

  Stream<List<Guest>> watchGuests(String eventCode) {
    return _guestsCollection(eventCode)
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(Guest.fromFirestore)
          .toList(growable: false);
    });
  }

  Stream<int> watchGuestCount(String eventCode) {
    return _guestsCollection(eventCode).snapshots().map(
          (snapshot) => snapshot.docs.length,
        );
  }

  Future<void> updateGuest({
    required String eventCode,
    required Guest guest,
  }) async {
    if (guest.id.trim().isEmpty) {
      throw ArgumentError(
        'Impossibile aggiornare un invitato senza ID.',
      );
    }

    await _guestsCollection(eventCode).doc(guest.id).update({
      'firstName': guest.firstName,
      'lastName': guest.lastName,
      'fullName': guest.fullName,
      'email': guest.email,
      'phone': guest.phone,
      'attendance': guest.attendance.firestoreValue,
      'allergies': guest.allergies,
      'intolerances': guest.intolerances,
      'preferences': guest.preferences,
      'notes': guest.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteGuest({
    required String eventCode,
    required String guestId,
  }) async {
    final normalizedGuestId = guestId.trim();

    if (normalizedGuestId.isEmpty) {
      throw ArgumentError(
        'Impossibile eliminare un invitato senza ID.',
      );
    }

    await _guestsCollection(eventCode)
        .doc(normalizedGuestId)
        .delete();
  }
}