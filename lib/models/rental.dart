import 'package:cloud_firestore/cloud_firestore.dart';

/// One equipment line saved inside a rental.
class RentalItem {
  final String equipmentId;
  final String name;
  final double pricePerHour;
  final int quantity;

  const RentalItem({
    required this.equipmentId,
    required this.name,
    required this.pricePerHour,
    required this.quantity,
  });

  factory RentalItem.fromMap(Map<String, dynamic> m) => RentalItem(
        equipmentId: m['equipmentId'] ?? '',
        name: m['name'] ?? '',
        pricePerHour: (m['pricePerHour'] as num?)?.toDouble() ?? 0,
        quantity: (m['quantity'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'equipmentId': equipmentId,
        'name': name,
        'pricePerHour': pricePerHour,
        'quantity': quantity,
      };
}

/// A rental transaction in Firestore: rentals/{id}
/// status is "rented" until the owner marks it "returned".
class Rental {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final List<RentalItem> items;
  final int hours;
  final double total;
  final String status;
  final DateTime rentDate;
  final String rentDay; // "yyyy-MM-dd" -> used by the daily report
  final DateTime? returnDate;
  final String? returnDay;

  const Rental({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.items,
    required this.hours,
    required this.total,
    required this.status,
    required this.rentDate,
    required this.rentDay,
    this.returnDate,
    this.returnDay,
  });

  static const statusRented = 'rented';
  static const statusReturned = 'returned';

  bool get isReturned => status == statusReturned;
  int get piecesCount => items.fold(0, (acc, i) => acc + i.quantity);

  factory Rental.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Rental(
      id: doc.id,
      userId: d['userId'] ?? '',
      userName: d['userName'] ?? '',
      userEmail: d['userEmail'] ?? '',
      items: ((d['items'] as List?) ?? [])
          .map((e) => RentalItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      hours: (d['hours'] as num?)?.toInt() ?? 1,
      total: (d['total'] as num?)?.toDouble() ?? 0,
      status: d['status'] ?? statusRented,
      rentDate: (d['rentDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      rentDay: d['rentDay'] ?? '',
      returnDate: (d['returnDate'] as Timestamp?)?.toDate(),
      returnDay: d['returnDay'],
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'items': items.map((e) => e.toMap()).toList(),
        'hours': hours,
        'total': total,
        'status': status,
        'rentDate': Timestamp.fromDate(rentDate),
        'rentDay': rentDay,
        'returnDate': returnDate == null ? null : Timestamp.fromDate(returnDate!),
        'returnDay': returnDay,
      };
}
