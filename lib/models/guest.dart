import 'package:cloud_firestore/cloud_firestore.dart';

enum AttendanceStatus {
  yes,
  maybe,
  no,
}

extension AttendanceStatusExtension on AttendanceStatus {
  String get firestoreValue {
    switch (this) {
      case AttendanceStatus.yes:
        return 'yes';
      case AttendanceStatus.maybe:
        return 'maybe';
      case AttendanceStatus.no:
        return 'no';
    }
  }

  String get label {
    switch (this) {
      case AttendanceStatus.yes:
        return 'Partecipa';
      case AttendanceStatus.maybe:
        return 'Forse';
      case AttendanceStatus.no:
        return 'Non partecipa';
    }
  }

  static AttendanceStatus fromFirestore(String value) {
    switch (value) {
      case 'yes':
        return AttendanceStatus.yes;
      case 'maybe':
        return AttendanceStatus.maybe;
      case 'no':
        return AttendanceStatus.no;
      default:
        return AttendanceStatus.maybe;
    }
  }
}

class Guest {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final AttendanceStatus attendance;
  final List<String> allergies;
  final List<String> intolerances;
  final List<String> preferences;
  final String notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Guest({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.attendance,
    required this.allergies,
    required this.intolerances,
    required this.preferences,
    required this.notes,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName {
    return '$firstName $lastName'.trim();
  }

  bool get hasFoodRequirements {
    return allergies.isNotEmpty ||
        intolerances.isNotEmpty ||
        preferences.isNotEmpty ||
        notes.trim().isNotEmpty;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'attendance': attendance.firestoreValue,
      'allergies': allergies,
      'intolerances': intolerances,
      'preferences': preferences,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory Guest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError(
        'Il documento invitato ${document.id} non contiene dati.',
      );
    }

    return Guest(
      id: document.id,
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      attendance: AttendanceStatusExtension.fromFirestore(
        data['attendance'] as String? ?? 'maybe',
      ),
      allergies: _readStringList(data['allergies']),
      intolerances: _readStringList(data['intolerances']),
      preferences: _readStringList(data['preferences']),
      notes: data['notes'] as String? ?? '',
      createdAt: _readDateTime(data['createdAt']),
      updatedAt: _readDateTime(data['updatedAt']),
    );
  }

  Guest copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    AttendanceStatus? attendance,
    List<String>? allergies,
    List<String>? intolerances,
    List<String>? preferences,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Guest(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      attendance: attendance ?? this.attendance,
      allergies: allergies ?? this.allergies,
      intolerances: intolerances ?? this.intolerances,
      preferences: preferences ?? this.preferences,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static List<String> _readStringList(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static DateTime? _readDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    return null;
  }
}