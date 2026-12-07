import 'package:cloud_firestore/cloud_firestore.dart';

/// A category in Firestore: categories/{id}, e.g. Padel Rackets, Balls.
class Category {
  final String id, name;
  const Category(this.id, this.name);

  factory Category.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Category(doc.id, doc.data()?['name'] ?? '');
}
