import 'package:flutter/material.dart';

import '../../core/ui.dart';
import '../../models/category.dart';
import '../../services/catalog_service.dart';
import '../../widgets/equipment_widgets.dart';

/// All the equipment inside one category.
class CategoryProductsScreen extends StatelessWidget {
  final Category category;
  const CategoryProductsScreen(this.category, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(category.name),
      actions: const [CartBadgeButton()],
    ),
    body: liveList(
      CatalogService.instance.equipmentByCategory(category.id),
      'No equipment in this category yet.',
      (list) => SingleChildScrollView(child: EquipmentGrid(list)),
    ),
  );
}
