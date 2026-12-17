import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/formatters.dart';
import '../core/ui.dart';
import '../models/equipment.dart';
import '../providers/cart_provider.dart';
import '../screens/player/equipment_details_screen.dart';

/// Icon for a category name (Rackets, Balls, Shoes, Bags ...).
IconData categoryIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('racket') || n.contains('racquet')) return Icons.sports_tennis;
  if (n.contains('ball')) return Icons.sports_baseball;
  if (n.contains('shoe')) return Icons.directions_run;
  if (n.contains('bag')) return Icons.backpack_outlined;
  if (n.contains('cloth') || n.contains('shirt')) return Icons.checkroom;
  if (n.contains('access')) return Icons.watch_outlined;
  return Icons.category_outlined;
}

/// Equipment picture, or the category icon when there is no picture.
class EquipmentImage extends StatelessWidget {
  final Equipment equipment;
  final double iconSize;
  const EquipmentImage(this.equipment, {super.key, this.iconSize = 48});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = Container(
      color: scheme.primaryContainer,
      child: Icon(categoryIcon(equipment.categoryName), size: iconSize),
    );
    if (equipment.imageUrl.isEmpty) return icon;
    return Image.network(
      equipment.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => icon,
    );
  }
}

/// Grid of equipment cards (2 per row). Tap a card to open its details.
class EquipmentGrid extends StatelessWidget {
  final List<Equipment> list;
  const EquipmentGrid(this.list, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true, // so it can sit inside another list
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.72,
      children: [
        for (final e in list)
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => openPage(context, EquipmentDetailsScreen(e)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: EquipmentImage(e)),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: bold,
                        ),
                        Text(
                          '${Fmt.money(e.pricePerHour)} / h',
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                        Text(
                          e.inStock
                              ? '${e.quantity} available'
                              : 'Out of stock',
                          style: TextStyle(
                            color: e.inStock ? null : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Cart icon with a badge: how many pieces are in the cart.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().totalPieces;
    return IconButton(
      tooltip: 'Rental cart',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
