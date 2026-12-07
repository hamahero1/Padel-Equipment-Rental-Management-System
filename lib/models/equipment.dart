import 'package:cloud_firestore/cloud_firestore.dart';

/// A piece of equipment in Firestore: equipment/{id}
class Equipment {
  final String id, name, description, categoryId, categoryName;
  final double pricePerHour; // price of ONE piece for ONE hour
  final int quantity; // pieces available for rent now
  final String barcode; // used by "search by barcode"
  final String imageUrl; // optional picture link (empty = show an icon)

  const Equipment({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.pricePerHour,
    required this.quantity,
    required this.barcode,
    required this.imageUrl,
  });

  bool get inStock => quantity > 0;

  factory Equipment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Equipment(
      id: doc.id,
      name: d['name'] ?? '',
      description: d['description'] ?? '',
      categoryId: d['categoryId'] ?? '',
      categoryName: d['categoryName'] ?? '',
      pricePerHour: (d['pricePerHour'] as num?)?.toDouble() ?? 0,
      quantity: (d['quantity'] as num?)?.toInt() ?? 0,
      barcode: d['barcode'] ?? '',
      imageUrl: d['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'nameLower': name.toLowerCase(), // for sorting by name
    'description': description,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'pricePerHour': pricePerHour,
    'quantity': quantity,
    'barcode': barcode,
    'imageUrl': imageUrl,
  };
}
