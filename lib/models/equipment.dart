import 'package:cloud_firestore/cloud_firestore.dart';

/// A piece of equipment in Firestore: equipment/{id}
class Equipment {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String categoryName;

  /// Rental price for ONE piece for ONE hour.
  final double pricePerHour;

  /// How many pieces are available for rent right now.
  final int quantity;

  /// Barcode printed on the item (used by "search by barcode").
  final String barcode;

  /// Optional picture link (https://...). Empty = show an icon.
  final String imageUrl;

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
        'nameLower': name.toLowerCase(),
        'description': description,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'pricePerHour': pricePerHour,
        'quantity': quantity,
        'barcode': barcode,
        'imageUrl': imageUrl,
      };
}
