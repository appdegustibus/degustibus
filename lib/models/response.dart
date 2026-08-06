import 'package:cloud_firestore/cloud_firestore.dart';

class GuestResponse {
  final String id;
  final String eventCode;
  final String guestName;
  final String attendance;
  final String allergies;
  final String intolerances;
  final String preferences;
  final String notes;
  final DateTime? createdAt;

  const GuestResponse({
    required this.id,
    required this.eventCode,
    required this.guestName,
    required this.attendance,
    required this.allergies,
    required this.intolerances,
    required this.preferences,
    required this.notes,
    this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'eventCode': eventCode,
      'guestName': guestName,
      'attendance': attendance,
      'allergies': allergies,
      'intolerances': intolerances,
      'preferences': preferences,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory GuestResponse.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;

    return GuestResponse(
      id: doc.id,
      eventCode: data['eventCode'] ?? '',
      guestName: data['guestName'] ?? '',
      attendance: data['attendance'] ?? '',
      allergies: data['allergies'] ?? '',
      intolerances: data['intolerances'] ?? '',
      preferences: data['preferences'] ?? '',
      notes: data['notes'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}