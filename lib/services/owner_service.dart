import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/equipment.dart';

/// Facility owner: add / edit / delete categories and equipment.
class OwnerService {
  static final instance = OwnerService();
  final _db = FirebaseFirestore.instance;
  late final _categories = _db.collection('categories');
  late final _equipment = _db.collection('equipment');
  final _now = FieldValue.serverTimestamp();

  // ---------- Categories ----------
  Future<void> addCategory(String name) async {
    final same = await _categories.where('name', isEqualTo: name).get();
    if (same.docs.isNotEmpty) {
      throw Exception('Category "$name" already exists.');
    }
    await _categories.add({'name': name, 'createdAt': _now});
  }

  /// Renames a category and the category name saved in its equipment.
  Future<void> renameCategory(Category c, String name) async {
    final batch = _db.batch()..update(_categories.doc(c.id), {'name': name});
    for (final doc in (await _itemsOf(c)).docs) {
      batch.update(doc.reference, {'categoryName': name});
    }
    await batch.commit();
  }

  /// Deletes a category ONLY if it has no equipment.
  Future<void> deleteCategory(Category c) async {
    if ((await _itemsOf(c)).docs.isNotEmpty) {
      throw Exception('Move or delete the equipment of "${c.name}" first.');
    }
    await _categories.doc(c.id).delete();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _itemsOf(Category c) =>
      _equipment.where('categoryId', isEqualTo: c.id).get();

  // ---------- Equipment ----------
  /// Adds new equipment (id is empty) or updates existing equipment.
  Future<void> saveEquipment(Equipment e) async {
    if (e.barcode.isNotEmpty) {
      final same = await _equipment
          .where('barcode', isEqualTo: e.barcode)
          .get();
      if (same.docs.any((d) => d.id != e.id)) {
        throw Exception('Another equipment already uses this barcode.');
      }
    }
    e.id.isEmpty
        ? await _equipment.add({...e.toMap(), 'createdAt': _now})
        : await _equipment.doc(e.id).update({...e.toMap(), 'updatedAt': _now});
  }

  Future<void> deleteEquipment(String id) => _equipment.doc(id).delete();

  /// Quick change of rental price and available quantity.
  Future<void> setPriceAndQuantity(String id, double price, int quantity) =>
      _equipment.doc(id).update({'pricePerHour': price, 'quantity': quantity});
}
