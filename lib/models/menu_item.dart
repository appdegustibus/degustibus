import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItem {
  final String id;
  final String name;
  final String course;
  final List<String> allergens;
  final List<String> dietaryTags;
  final String notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MenuItem({
    required this.id,
    required this.name,
    required this.course,
    required this.allergens,
    required this.dietaryTags,
    required this.notes,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'course': course,
      'allergens': allergens,
      'dietaryTags': dietaryTags,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory MenuItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw StateError(
        'Il piatto ${document.id} non contiene dati.',
      );
    }

    return MenuItem(
      id: document.id,
      name: data['name'] as String? ?? '',
      course: data['course'] as String? ?? 'Altro',
      allergens: _readStringList(data['allergens']),
      dietaryTags: _readStringList(data['dietaryTags']),
      notes: data['notes'] as String? ?? '',
      createdAt: _readDateTime(data['createdAt']),
      updatedAt: _readDateTime(data['updatedAt']),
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