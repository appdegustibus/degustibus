import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/menu_item.dart';

class MenuService {
  MenuService._();

  static final MenuService instance = MenuService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _menuCollection(
    String eventCode,
  ) {
    final normalizedCode =
        eventCode.trim().toUpperCase();

    if (normalizedCode.isEmpty) {
      throw ArgumentError(
        'Il codice evento non può essere vuoto.',
      );
    }

    return _firestore
        .collection('events')
        .doc(normalizedCode)
        .collection('menu');
  }

  Stream<List<MenuItem>> watchMenu(String eventCode) {
    return _menuCollection(eventCode)
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(MenuItem.fromFirestore)
          .toList(growable: false);
    });
  }

  Future<String> createMenuItem({
    required String eventCode,
    required MenuItem item,
  }) async {
    final document =
        await _menuCollection(eventCode).add(
      item.toFirestore(),
    );

    return document.id;
  }

  Future<void> updateMenuItem({
    required String eventCode,
    required MenuItem item,
  }) async {
    if (item.id.trim().isEmpty) {
      throw ArgumentError(
        'Impossibile aggiornare un piatto senza ID.',
      );
    }

    await _menuCollection(eventCode)
        .doc(item.id)
        .update({
      'name': item.name,
      'course': item.course,
      'allergens': item.allergens,
      'dietaryTags': item.dietaryTags,
      'notes': item.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMenuItem({
    required String eventCode,
    required String itemId,
  }) async {
    final normalizedId = itemId.trim();

    if (normalizedId.isEmpty) {
      throw ArgumentError(
        'Impossibile eliminare un piatto senza ID.',
      );
    }

    await _menuCollection(eventCode)
        .doc(normalizedId)
        .delete();
  }
}