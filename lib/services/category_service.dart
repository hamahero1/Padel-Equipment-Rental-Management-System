import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';

/// Category operations used by the owner category screen.
class CategoryService {
  static final instance = CategoryService();
  final _db = FirebaseFirestore.instance;
  late final _categories = _db.collection('categories');
  late final _equipment = _db.collection('equipment');

  Future<void> add(String name) async {
    final same = await _categories.where('name', isEqualTo: name).get();
    if (same.docs.isNotEmpty) {
      throw Exception('Category "$name" already exists.');
    }
    await _categories.add({
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rename(Category category, String name) async {
    final items = await _itemsOf(category);
    final batch = _db.batch();
    batch.update(_categories.doc(category.id), {'name': name});
    for (final item in items.docs) {
      batch.update(item.reference, {'categoryName': name});
    }
    await batch.commit();
  }

  Future<void> delete(Category category) async {
    if ((await _itemsOf(category)).docs.isNotEmpty) {
      throw Exception(
        'Move or delete the equipment of "${category.name}" first.',
      );
    }
    await _categories.doc(category.id).delete();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _itemsOf(Category category) =>
      _equipment.where('categoryId', isEqualTo: category.id).get();
}
