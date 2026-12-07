import 'package:cloud_firestore/cloud_firestore.dart';

/// One equipment line saved inside a rental.
class RentalItem {
  final String equipmentId, name;
  final double pricePerHour;
  final int quantity;
  const RentalItem(
    this.equipmentId,
    this.name,
    this.pricePerHour,
    this.quantity,
  );

  factory RentalItem.fromMap(Map m) => RentalItem(
    m['equipmentId'] ?? '',
    m['name'] ?? '',
    (m['pricePerHour'] as num?)?.toDouble() ?? 0,
    (m['quantity'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'equipmentId': equipmentId,
    'name': name,
    'pricePerHour': pricePerHour,
    'quantity': quantity,
  };
}

/// A rental in Firestore: rentals/{id}. status "rented" until "returned".
/// rentDay / returnDay ("yyyy-MM-dd") are used by the daily report.
class Rental {
  final String id, userName, userEmail;
  final List<RentalItem> items;
  final int hours;
  final double total;
  final bool isReturned;
  final DateTime rentDate;
  final DateTime? returnDate;

  const Rental({
    required this.id,
    required this.userName,
    required this.userEmail,
    required this.items,
    required this.hours,
    required this.total,
    required this.isReturned,
    required this.rentDate,
    this.returnDate,
  });

  int get piecesCount => items.fold(0, (n, i) => n + i.quantity);

  factory Rental.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Rental(
      id: doc.id,
      userName: d['userName'] ?? '',
      userEmail: d['userEmail'] ?? '',
      items: [for (final m in d['items'] ?? []) RentalItem.fromMap(m)],
      hours: (d['hours'] as num?)?.toInt() ?? 1,
      total: (d['total'] as num?)?.toDouble() ?? 0,
      isReturned: d['status'] == 'returned',
      rentDate: (d['rentDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      returnDate: (d['returnDate'] as Timestamp?)?.toDate(),
    );
  }
}
