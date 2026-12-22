import 'package:flutter/material.dart';

import '../../core/ui.dart';
import '../../core/validators.dart';
import '../../models/category.dart';
import '../../models/equipment.dart';
import '../../services/catalog_service.dart';
import '../../services/owner_service.dart';
import '../search/barcode_scanner_screen.dart';

/// Add new equipment (equipment == null) or edit existing equipment.
class EquipmentFormScreen extends StatefulWidget {
  final Equipment? equipment;
  const EquipmentFormScreen([this.equipment, Key? key]) : super(key: key);

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _form = GlobalKey<FormState>();
  late final e = widget.equipment;
  late final _name = TextEditingController(text: e?.name);
  late final _price = TextEditingController(text: e?.pricePerHour.toString());
  late final _quantity = TextEditingController(text: e?.quantity.toString());
  late final _barcode = TextEditingController(text: e?.barcode);
  late final _image = TextEditingController(text: e?.imageUrl);
  late final _description = TextEditingController(text: e?.description);
  late String? _categoryId = e?.categoryId;
  bool _saving = false;

  Future<void> _save(List<Category> categories) async {
    if (!_form.currentState!.validate()) return;
    final category = categories.firstWhere((c) => c.id == _categoryId);
    setState(() => _saving = true);
    try {
      await OwnerService.instance.saveEquipment(
        Equipment(
          id: e?.id ?? '', // empty id = add new
          name: _name.text.trim(),
          description: _description.text.trim(),
          categoryId: category.id,
          categoryName: category.name,
          pricePerHour: double.parse(_price.text.trim()),
          quantity: int.parse(_quantity.text.trim()),
          barcode: _barcode.text.trim(),
          imageUrl: _image.text.trim(),
        ),
      );
      if (!mounted) return;
      showMsg(context, e == null ? 'Equipment added' : 'Equipment updated');
      Navigator.pop(context);
    } catch (err) {
      if (mounted) showMsg(context, err);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(e == null ? 'Add equipment' : 'Edit equipment'),
      ),
      body: liveList(
        CatalogService.instance.categories(),
        'Create a category first (Owner > Categories).',
        (categories) {
          // If the saved category was deleted, the owner must choose a new one.
          if (!categories.any((c) => c.id == _categoryId)) _categoryId = null;
          const number = TextInputType.numberWithOptions(decimal: true);
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                field(
                  _name,
                  'Name',
                  words: true,
                  validator: (v) => Validators.required(v, 'Name'),
                ),
                gap,
                DropdownButtonFormField(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => _categoryId = v,
                  validator: (v) => v == null ? 'Choose a category' : null,
                ),
                gap,
                field(
                  _price,
                  'Rental price / hour',
                  type: number,
                  validator: (v) => Validators.positiveNumber(v, 'Price'),
                ),
                gap,
                field(
                  _quantity,
                  'Available quantity',
                  type: TextInputType.number,
                  validator: (v) => Validators.nonNegativeInt(v, 'Quantity'),
                ),
                gap,
                field(
                  _barcode,
                  'Barcode (optional)',
                  suffix: IconButton(
                    tooltip: 'Scan with camera',
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: () async => _barcode.text =
                        await openPage<String>(
                          context,
                          const BarcodeScannerScreen(),
                        ) ??
                        _barcode.text,
                  ),
                ),
                gap,
                field(_image, 'Image URL (optional)', type: TextInputType.url),
                gap,
                field(_description, 'Description', maxLines: 4),
                gap,
                busyButton(
                  _saving,
                  e == null ? 'Add equipment' : 'Save changes',
                  () => _save(categories),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
