import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String code;
  final String name;
  final String location;
  final String organizer;
  final String description;
  final DateTime dateTime;
  final DateTime? createdAt;

  const Event({
    required this.code,
    required this.name,
    required this.location,
    required this.organizer,
    required this.description,
    required this.dateTime,
    this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'code': code,
      'name': name,
      'location': location,
      'organizer': organizer,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'preparation',
      'guestCount': 0,
    };
  }

  factory Event.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError(
        'Il documento Firestore ${document.id} non contiene dati.',
      );
    }

    final dateTimeValue = data['dateTime'];
    final createdAtValue = data['createdAt'];

    return Event(
      code: data['code'] as String? ?? document.id,
      name: data['name'] as String? ?? '',
      location: data['location'] as String? ?? '',
      organizer: data['organizer'] as String? ?? '',
      description: data['description'] as String? ?? '',
      dateTime: dateTimeValue is Timestamp
          ? dateTimeValue.toDate()
          : DateTime.now(),
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : null,
    );
  }

  Event copyWith({
    String? code,
    String? name,
    String? location,
    String? organizer,
    String? description,
    DateTime? dateTime,
    DateTime? createdAt,
  }) {
    return Event(
      code: code ?? this.code,
      name: name ?? this.name,
      location: location ?? this.location,
      organizer: organizer ?? this.organizer,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}