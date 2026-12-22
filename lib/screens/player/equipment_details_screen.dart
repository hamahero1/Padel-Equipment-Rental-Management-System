import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/formatters.dart';
import '../../core/ui.dart';
import '../../models/equipment.dart';
import '../../providers/cart_provider.dart';
import '../../services/catalog_service.dart';
import '../../widgets/equipment_widgets.dart';

/// Details of one piece of equipment + "Add to cart".
class EquipmentDetailsScreen extends StatefulWidget {
  final Equipment equipment;
  const EquipmentDetailsScreen(this.equipment, {super.key});

  @override
  State<EquipmentDetailsScreen> createState() => _EquipmentDetailsScreenState();
}

class _EquipmentDetailsScreenState extends State<EquipmentDetailsScreen> {
  int _quantity = 1;

  void _addToCart(Equipment e) {
    if (!context.read<CartProvider>().add(e, _quantity)) {
      showMsg(context, 'Not enough stock for the requested quantity.');
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added $_quantity x ${e.name} to the cart'),
          action: SnackBarAction(
            label: 'VIEW CART',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
        ),
      );
    setState(() => _quantity = 1);
  }

  @override
  Widget build(BuildContext context) {
    // Live data: the owner may change the price or stock at any time.
    return StreamBuilder(
      stream: CatalogService.instance.equipmentById(widget.equipment.id),
      initialData: widget.equipment,
      builder: (context, snap) {
        final e = snap.data;
        if (e == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This equipment was removed.')),
          );
        }
        final text = Theme.of(context).textTheme;
        final inCart = context.watch<CartProvider>().quantityOf(e.id);
        final canAdd = e.quantity - inCart; // pieces the player can still add
        return Scaffold(
          appBar: AppBar(
            title: Text(e.name),
            actions: const [CartBadgeButton()],
          ),
          body: ListView(
            children: [
              AspectRatio(
                aspectRatio: 1.6,
                child: EquipmentImage(e, iconSize: 96),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Chip(
                      avatar: Icon(categoryIcon(e.categoryName)),
                      label: Text(e.categoryName),
                    ),
                    Text(e.name, style: text.headlineSmall?.merge(bold)),
                    Text(
                      '${Fmt.money(e.pricePerHour)} per hour',
                      style: text.titleMedium,
                    ),
                    Text(
                      '${e.inStock ? '${e.quantity} available' : 'Out of stock'}'
                      '${inCart > 0 ? '  •  $inCart in your cart' : ''}',
                      style: TextStyle(
                        color: e.inStock ? Colors.green : Colors.red,
                      ),
                    ),
                    // Picture of the barcode (EAN-13 if 13 digits, else Code 128).
                    if (e.barcode.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: BarcodeWidget(
                          barcode: RegExp(r'^\d{13}$').hasMatch(e.barcode)
                              ? Barcode.ean13()
                              : Barcode.code128(),
                          data: e.barcode,
                          height: 90,
                          errorBuilder: (_, _) => Text('Barcode: ${e.barcode}'),
                        ),
                      ),
                    const Divider(height: 32),
                    Text('Description', style: text.titleMedium),
                    Text(
                      e.description.isEmpty ? 'No description.' : e.description,
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton.outlined(
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('   $_quantity   ', style: text.titleLarge),
                IconButton.outlined(
                  onPressed: _quantity < canAdd
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _quantity <= canAdd ? () => _addToCart(e) : null,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Add to cart'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
