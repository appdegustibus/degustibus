import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/response.dart';

class ResponseService {
  ResponseService._();

  static final ResponseService instance = ResponseService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _responsesCollection {
    return _firestore.collection('responses');
  }

  Future<String> createResponse(GuestResponse response) async {
    final document = await _responsesCollection.add(
      response.toFirestore(),
    );

    return document.id;
  }

  Stream<List<GuestResponse>> watchResponsesForEvent(
    String eventCode,
  ) {
    return _responsesCollection
        .where('eventCode', isEqualTo: eventCode)
        .snapshots()
        .map((snapshot) {
      final responses = snapshot.docs
          .map(GuestResponse.fromFirestore)
          .toList();

      responses.sort((first, second) {
        final firstDate =
            first.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final secondDate =
            second.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        return secondDate.compareTo(firstDate);
      });

      return responses;
    });
  }

  Future<GuestResponse?> getResponse(String responseId) async {
    final document = await _responsesCollection.doc(responseId).get();

    if (!document.exists) {
      return null;
    }

    return GuestResponse.fromFirestore(document);
  }

  Future<void> updateResponse(GuestResponse response) async {
    if (response.id.isEmpty) {
      throw ArgumentError(
        'Impossibile aggiornare una risposta senza ID.',
      );
    }

    await _responsesCollection.doc(response.id).update({
      'guestName': response.guestName,
      'attendance': response.attendance,
      'allergies': response.allergies,
      'intolerances': response.intolerances,
      'preferences': response.preferences,
      'notes': response.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteResponse(String responseId) async {
    if (responseId.trim().isEmpty) {
      throw ArgumentError(
        'Impossibile eliminare una risposta senza ID.',
      );
    }

    await _responsesCollection.doc(responseId).delete();
  }
}