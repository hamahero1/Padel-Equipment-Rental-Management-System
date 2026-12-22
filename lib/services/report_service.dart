import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/formatters.dart';
import '../models/rental.dart';

/// Owner: rentals and returns of one day, and marking a rental as returned.
class ReportService {
  static final instance = ReportService();
  final _db = FirebaseFirestore.instance;

  Stream<List<Rental>> rentedOn(DateTime day) => _byDay('rentDay', day);

  Stream<List<Rental>> returnedOn(DateTime day) => _byDay('returnDay', day);

  Stream<List<Rental>> _byDay(String key, DateTime day) => _db
      .collection('rentals')
      .where(key, isEqualTo: Fmt.dayKey(day))
      .snapshots()
      .map((s) => s.docs.map(Rental.fromDoc).toList());

  /// Marks the rental as returned and puts the pieces back in stock.
  Future<void> markReturned(Rental r) => _db.runTransaction((tx) async {
    final rental = _db.collection('rentals').doc(r.id);
    final current = await tx.get(rental);
    if (current.data()?['status'] == 'returned') {
      throw Exception('This rental is already returned.');
    }
    // All reads must come before the writes. Deleted equipment is skipped.
    final stock = <DocumentReference, int>{};
    for (final item in r.items) {
      final ref = _db.collection('equipment').doc(item.equipmentId);
      final doc = await tx.get(ref);
      if (doc.exists) stock[ref] = (stock[ref] ?? 0) + item.quantity;
    }
    final now = DateTime.now();
    tx.update(rental, {
      'status': 'returned',
      'returnDate': Timestamp.fromDate(now),
      'returnDay': Fmt.dayKey(now),
    });
    stock.forEach(
      (ref, n) => tx.update(ref, {'quantity': FieldValue.increment(n)}),
    );
  });
}
