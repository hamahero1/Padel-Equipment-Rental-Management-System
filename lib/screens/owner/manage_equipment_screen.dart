import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/ui.dart';
import '../../core/validators.dart';
import '../../models/equipment.dart';
import '../../services/catalog_service.dart';
import '../../services/owner_service.dart';
import 'equipment_form_screen.dart';

/// Owner: all equipment with add / edit / delete and "set price & quantity".
class ManageEquipmentScreen extends StatelessWidget {
  const ManageEquipmentScreen({super.key});

  Future<void> _delete(BuildContext context, Equipment e) async {
    final text = Text('"${e.name}" will be removed permanently.');
    if (await ask(context, 'Delete equipment?', text, 'Delete')) {
      await OwnerService.instance.deleteEquipment(e.id);
    }
  }

  /// Small dialog to change the rental price and available quantity.
  Future<void> _priceAndQuantity(BuildContext context, Equipment e) async {
    final price = TextEditingController(text: '${e.pricePerHour}');
    final qty = TextEditingController(text: '${e.quantity}');
    final fields = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        field(
          price,
          'Rental price per hour',
          type: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => Validators.positiveNumber(v, 'Price'),
        ),
        gap,
        field(
          qty,
          'Available quantity',
          type: TextInputType.number,
          validator: (v) => Validators.nonNegativeInt(v, 'Quantity'),
        ),
      ],
    );
    if (await ask(context, e.name, fields, 'Save')) {
      await OwnerService.instance.setPriceAndQuantity(
        e.id,
        double.parse(price.text.trim()),
        int.parse(qty.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    void edit([Equipment? e]) => openPage(context, EquipmentFormScreen(e));
    return Scaffold(
      appBar: AppBar(title: const Text('Equipment')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: edit,
        icon: const Icon(Icons.add),
        label: const Text('Add equipment'),
      ),
      body: liveList(
        CatalogService.instance.allEquipment(),
        'No equipment yet.\nTap "Add equipment".',
        (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            for (final e in list)
              Card(
                child: ListTile(
                  onTap: () => edit(e),
                  leading: CircleAvatar(
                    backgroundColor: e.inStock ? null : Colors.red.shade100,
                    child: Text('${e.quantity}'), // pieces available
                  ),
                  title: Text(e.name),
                  subtitle: Text(
                    '${e.categoryName} • ${Fmt.money(e.pricePerHour)}/h',
                  ),
                  trailing: PopupMenuButton(
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: () => edit(e),
                        child: const Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: () => _priceAndQuantity(context, e),
                        child: const Text('Set price & quantity'),
                      ),
                      PopupMenuItem(
                        value: () => _delete(context, e),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
