import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/equipment.dart';

/// The rental cart (kept in memory). Screens use it with
/// `context.watch<CartProvider>()` or `context.read<CartProvider>()`.
class CartProvider extends ChangeNotifier {
  final _items = <String, CartItem>{}; // key = equipment id
  static const minHours = 1, maxHours = 12;
  int hours = 1; // how many hours the player rents for

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;
  int get totalPieces => items.fold(0, (sum, i) => sum + i.quantity);
  double get costPerHour => items.fold(0, (sum, i) => sum + i.pricePerHour);

  /// TOTAL = (sum of price x quantity) x hours.
  double get total => costPerHour * hours;

  int quantityOf(String id) => _items[id]?.quantity ?? 0;

  /// Adds pieces. Returns false if there is not enough stock.
  bool add(Equipment e, [int quantity = 1]) {
    if (quantity <= 0) return false;
    if (quantityOf(e.id) + quantity > e.quantity) return false;
    _items.putIfAbsent(e.id, () => CartItem(e, 0)).quantity += quantity;
    notifyListeners();
    return true;
  }

  /// Sets the quantity of one line (0 removes it). False if over the stock.
  bool setQuantity(String id, int quantity) {
    final item = _items[id];
    if (item == null || quantity > item.equipment.quantity) return false;
    quantity <= 0 ? _items.remove(id) : item.quantity = quantity;
    notifyListeners();
    return true;
  }

  void remove(String id) => setQuantity(id, 0);

  void setHours(int h) {
    hours = h.clamp(minHours, maxHours);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    hours = 1;
    notifyListeners();
  }
}
