import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/equipment.dart';

/// READ-ONLY access to categories and equipment.
/// (Adding / editing / deleting is in owner_service.dart - Member 6.)
class CatalogService {
  CatalogService._();
  static final CatalogService instance = CatalogService._();

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get categoriesRef =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get equipmentRef =>
      _db.collection('equipment');

  /// Live list of all categories, sorted by name.
  Stream<List<Category>> categories() {
    return categoriesRef.orderBy('name').snapshots().map(
          (snap) => snap.docs.map(Category.fromDoc).toList(),
        );
  }

  /// Live list of all equipment, sorted by name.
  Stream<List<Equipment>> allEquipment() {
    return equipmentRef.orderBy('nameLower').snapshots().map(
          (snap) => snap.docs.map(Equipment.fromDoc).toList(),
        );
  }

  /// Live list of the equipment in one category.
  Stream<List<Equipment>> equipmentByCategory(String categoryId) {
    return equipmentRef
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Equipment.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  /// Live updates of a single piece of equipment.
  Stream<Equipment?> equipmentById(String id) {
    return equipmentRef
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? Equipment.fromDoc(doc) : null);
  }

  /// Finds equipment by its barcode (null if not found).
  Future<Equipment?> findByBarcode(String barcode) async {
    final snap = await equipmentRef
        .where('barcode', isEqualTo: barcode.trim())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return Equipment.fromDoc(snap.docs.first);
  }
}
