import 'equipment.dart';

/// One line in the rental cart (equipment + how many pieces).
class CartItem {
  final Equipment equipment;
  int quantity;

  CartItem({required this.equipment, this.quantity = 1});

  /// Price of this line for ONE hour.
  double get pricePerHour => equipment.pricePerHour * quantity;
}
