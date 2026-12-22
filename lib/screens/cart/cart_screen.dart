import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/formatters.dart';
import '../../core/ui.dart';
import '../../providers/cart_provider.dart';
import '../../services/auth_service.dart';
import '../../services/rental_service.dart';

/// Rental cart: edit quantities, choose hours, see the total and submit.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _submitting = false;

  Future<void> _submit(CartProvider cart) async {
    final text =
        '${cart.totalPieces} piece(s) for ${cart.hours} hour(s)\n\n'
        'Total: ${Fmt.money(cart.total)}';
    if (!await ask(context, 'Confirm rental', Text(text))) return;
    setState(() => _submitting = true);
    try {
      final user = await AuthService.instance.currentProfile();
      if (user == null) throw Exception('Please log in again.');
      await RentalService.instance.submitRental(user, cart.items, cart.hours);
      cart.clear();
      if (!mounted) return;
      showMsg(context, 'Rental submitted successfully!');
      Navigator.pushReplacementNamed(context, AppRoutes.myRentals);
    } catch (e) {
      if (mounted) showMsg(context, e);
    }
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);
    Widget row(String label, String value, [TextStyle? style]) => Row(
      children: [
        Text(label, style: style),
        const Spacer(),
        Text(value, style: style),
      ],
    );
    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rental cart')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 80,
                color: theme.colorScheme.outline,
              ),
              const Text('\nYour rental cart is empty\n'),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Browse equipment'),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental cart'),
        actions: [
          IconButton(
            tooltip: 'Empty cart',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: cart.clear,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final item in cart.items)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: const CircleAvatar(
                  radius: 26,
                  child: Icon(Icons.sports_tennis),
                ),
                title: Text(item.equipment.name, style: bold),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${Fmt.money(item.equipment.pricePerHour)} / hour'),
                    Text('Subtotal: ${Fmt.money(item.pricePerHour)} / hour'),
                    Row(
                      children: [
                        IconButton.outlined(
                          onPressed: () => cart.setQuantity(
                            item.equipment.id,
                            item.quantity - 1,
                          ),
                          icon: const Icon(Icons.remove, size: 18),
                        ),
                        Text('  ${item.quantity}  ', style: bold),
                        IconButton.outlined(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: () {
                            if (!cart.setQuantity(
                              item.equipment.id,
                              item.quantity + 1,
                            )) {
                              showMsg(
                                context,
                                'Only ${item.equipment.quantity} available.',
                              );
                            }
                          },
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => cart.remove(item.equipment.id),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          // Rental duration in hours
          Card(
            child: ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Rental duration', style: bold),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: cart.hours > CartProvider.minHours
                        ? () => cart.setHours(cart.hours - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${cart.hours} h', style: bold),
                  IconButton(
                    onPressed: cart.hours < CartProvider.maxHours
                        ? () => cart.setHours(cart.hours + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Total shown BEFORE submitting
      bottomNavigationBar: Card(
        margin: EdgeInsets.zero,
        child: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row('Pieces', '${cart.totalPieces}'),
              row('Cost per hour', Fmt.money(cart.costPerHour)),
              row('Hours', 'x ${cart.hours}'),
              const Divider(),
              row(
                'Total',
                Fmt.money(cart.total),
                theme.textTheme.titleLarge?.merge(bold),
              ),
              gap,
              busyButton(_submitting, 'Submit rental', () => _submit(cart)),
            ],
          ),
        ),
      ),
    );
  }
}
