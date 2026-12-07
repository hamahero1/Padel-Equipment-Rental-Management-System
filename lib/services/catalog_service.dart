import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/equipment.dart';

/// READ-ONLY access to categories and equipment (live from Firestore).
/// Adding / editing / deleting is in owner_service.dart (Member 6).
class CatalogService {
  static final instance = CatalogService();
  final _equipment = FirebaseFirestore.instance.collection('equipment');

  Stream<List<Category>> categories() => FirebaseFirestore.instance
      .collection('categories')
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(Category.fromDoc).toList());

  Stream<List<Equipment>> allEquipment() =>
      _list(_equipment.orderBy('nameLower'));

  Stream<List<Equipment>> equipmentByCategory(String categoryId) =>
      _list(_equipment.where('categoryId', isEqualTo: categoryId), sort: true);

  Stream<Equipment?> equipmentById(String id) => _equipment
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? Equipment.fromDoc(doc) : null);

  /// Equipment with this barcode, or null.
  Future<Equipment?> findByBarcode(String barcode) async {
    final s = await _equipment
        .where('barcode', isEqualTo: barcode.trim())
        .get();
    return s.docs.isEmpty ? null : Equipment.fromDoc(s.docs.first);
  }

  Stream<List<Equipment>> _list(
    Query<Map<String, dynamic>> q, {
    bool sort = false,
  }) => q.snapshots().map((s) {
    final list = s.docs.map(Equipment.fromDoc).toList();
    if (sort) {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return list;
  });
}
