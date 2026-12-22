import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/formatters.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/rental.dart';

/// Rental transactions: rentals/{id} in Firestore.
class RentalService {
  static final instance = RentalService();
  final _db = FirebaseFirestore.instance;
  late final _rentals = _db.collection('rentals');
  late final _equipment = _db.collection('equipment');

  /// Saves the cart as ONE rental in a Firestore transaction (all or nothing):
  /// checks the stock, lowers the quantity of every item, creates the rental.
  Future<void> submitRental(AppUser user, List<CartItem> items, int hours) =>
      _db.runTransaction((tx) async {
        final rentalItems = <Map<String, dynamic>>[];
        double perHour = 0;
        // 1) READ + CHECK every item first (Firestore: reads before writes).
        for (final item in items) {
          final e = item.equipment;
          final d = (await tx.get(_equipment.doc(e.id))).data();
          if (d == null) throw Exception('"${e.name}" is no longer available.');
          if ((d['quantity'] ?? 0) < item.quantity) {
            throw Exception('Only ${d['quantity']} "${e.name}" left in stock.');
          }
          final price = (d['pricePerHour'] as num?)?.toDouble() ?? 0;
          perHour += price * item.quantity;
          rentalItems.add(
            RentalItem(e.id, e.name, price, item.quantity).toMap(),
          );
        }
        // 2) WRITE: lower the stock and create the rental.
        for (final item in items) {
          tx.update(_equipment.doc(item.equipment.id), {
            'quantity': FieldValue.increment(-item.quantity),
          });
        }
        final now = DateTime.now();
        tx.set(_rentals.doc(), {
          'userId': user.uid,
          'userName': user.name,
          'userEmail': user.email,
          'items': rentalItems,
          'hours': hours,
          'total': perHour * hours,
          'status': 'rented',
          'rentDate': Timestamp.fromDate(now),
          'rentDay': Fmt.dayKey(now),
        });
      });

  /// Rentals of one player, newest first.
  Stream<List<Rental>> rentalsOfUser(String uid) =>
      _list(_rentals.where('userId', isEqualTo: uid));

  /// Rentals / returns made on one day (owner report).
  Stream<List<Rental>> rentedOn(DateTime day) =>
      _list(_rentals.where('rentDay', isEqualTo: Fmt.dayKey(day)));
  Stream<List<Rental>> returnedOn(DateTime day) => _list(
    _rentals.where('returnDay', isEqualTo: Fmt.dayKey(day)),
    byReturn: true,
  );

  Stream<List<Rental>> _list(
    Query<Map<String, dynamic>> q, {
    bool byReturn = false,
  }) => q.snapshots().map((s) {
    final list = s.docs.map(Rental.fromDoc).toList();
    list.sort(
      (a, b) => byReturn
          ? b.returnDate!.compareTo(a.returnDate!)
          : b.rentDate.compareTo(a.rentDate),
    );
    return list;
  });

  /// Owner marks a rental as returned: the stock goes back up.
  Future<void> markReturned(Rental rental) => _db.runTransaction((tx) async {
    final ref = _rentals.doc(rental.id);
    if ((await tx.get(ref)).data()?['status'] == 'returned') return;
    final snaps = [
      for (final i in rental.items) await tx.get(_equipment.doc(i.equipmentId)),
    ];
    for (var i = 0; i < snaps.length; i++) {
      if (!snaps[i].exists) continue; // equipment was deleted meanwhile
      tx.update(snaps[i].reference, {
        'quantity': FieldValue.increment(rental.items[i].quantity),
      });
    }
    final now = DateTime.now();
    tx.update(ref, {
      'status': 'returned',
      'returnDate': Timestamp.fromDate(now),
      'returnDay': Fmt.dayKey(now),
    });
  });
}
