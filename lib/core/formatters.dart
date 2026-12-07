import 'package:intl/intl.dart';

/// Money and date formatting.
class Fmt {
  static final _money = NumberFormat.currency(symbol: 'EGP ', decimalDigits: 2);
  static String money(num v) => _money.format(v);
  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);
  static String dateTime(DateTime d) =>
      DateFormat('dd MMM yyyy - hh:mm a').format(d);

  /// "2026-12-01": saved in Firestore to find the rentals of one day.
  static String dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
}
