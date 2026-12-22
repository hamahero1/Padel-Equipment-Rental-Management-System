import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/models/equipment.dart';
import 'package:padel_rental/providers/cart_provider.dart';

Equipment product(String id, double price, int stock) => Equipment(
  id: id,
  name: id,
  description: '',
  categoryId: 'rackets',
  categoryName: 'Rackets',
  pricePerHour: price,
  quantity: stock,
  barcode: '',
  imageUrl: '',
);

void main() {
  test('zero and negative additions leave the cart empty', () {
    final cart = CartProvider();
    final racket = product('racket', 40, 5);
    expect(cart.add(racket, 0), isFalse);
    expect(cart.add(racket, -1), isFalse);
    expect(cart.isEmpty, isTrue);
    expect(cart.total, 0);
  });
  test('multiple products and hours produce the rental total', () {
    final cart = CartProvider();
    expect(cart.add(product('racket', 40, 5), 2), isTrue);
    expect(cart.add(product('bag', 10, 2)), isTrue);
    cart.setHours(3);
    expect(cart.totalPieces, 3);
    expect(cart.costPerHour, 90);
    expect(cart.total, 270);
  });

  test('editing quantity updates totals and zero removes the line', () {
    final cart = CartProvider();
    cart.add(product('racket', 40, 5));
    expect(cart.setQuantity('racket', 3), isTrue);
    expect(cart.total, 120);
    expect(cart.setQuantity('racket', 0), isTrue);
    expect(cart.isEmpty, isTrue);
    expect(cart.total, 0);
  });

  test('stock limits reject additions and edits without changing the cart', () {
    final cart = CartProvider();
    final racket = product('racket', 40, 2);
    cart.add(racket, 2);
    expect(cart.add(racket), isFalse);
    expect(cart.setQuantity('racket', 3), isFalse);
    expect(cart.quantityOf('racket'), 2);
  });

  test('duration limits and clearing restore the expected state', () {
    final cart = CartProvider();
    cart.add(product('racket', 40, 2));
    cart.setHours(100);
    expect(cart.hours, 12);
    cart.setHours(0);
    expect(cart.hours, 1);
    cart.setHours(3);
    cart.clear();
    expect(cart.hours, 1);
    expect(cart.isEmpty, isTrue);
    expect(cart.total, 0);
  });
}
