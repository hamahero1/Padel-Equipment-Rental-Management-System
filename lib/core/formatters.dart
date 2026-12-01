import 'package:intl/intl.dart';

/// Money and date formatting helpers.
class Fmt {
  Fmt._();

  /// Change the currency symbol here if needed.
  static const currencySymbol = 'EGP ';
  static final _money =
      NumberFormat.currency(symbol: currencySymbol, decimalDigits: 2);
  static final _date = DateFormat('dd MMM yyyy');
  static final _dateTime = DateFormat('dd MMM yyyy - hh:mm a');
  static final _dayKey = DateFormat('yyyy-MM-dd');

  static String money(num value) => _money.format(value);
  static String date(DateTime d) => _date.format(d);
  static String dateTime(DateTime d) => _dateTime.format(d);

  /// Used in Firestore to search rentals/returns of a specific day,
  /// e.g. "2026-12-01".
  static String dayKey(DateTime d) => _dayKey.format(d);
}
