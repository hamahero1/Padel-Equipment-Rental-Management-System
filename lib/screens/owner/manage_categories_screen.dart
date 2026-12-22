import 'package:flutter/material.dart';

import '../../core/ui.dart';
import '../../core/validators.dart';
import '../../models/category.dart';
import '../../services/catalog_service.dart';
import '../../services/category_service.dart';

/// Owner: create / rename / delete categories.
class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  /// New category (c == null) or rename category c.
  Future<void> _save(BuildContext context, [Category? c]) async {
    final name = TextEditingController(text: c?.name);
    final input = field(
      name,
      'Category name',
      words: true,
      validator: (v) => Validators.required(v, 'Name'),
    );
    if (!await ask(
      context,
      c == null ? 'New category' : 'Rename category',
      input,
      'Save',
    )) {
      return;
    }
    final service = CategoryService.instance;
    try {
      c == null
          ? await service.add(name.text.trim())
          : await service.rename(c, name.text.trim());
      if (context.mounted && c == null) {
        showMsg(context, 'Category "${name.text.trim()}" created');
      }
    } catch (e) {
      if (context.mounted) showMsg(context, e);
    }
  }

  Future<void> _delete(BuildContext context, Category c) async {
    if (!await ask(
      context,
      'Delete category?',
      Text('Delete "${c.name}"?'),
      'Delete',
    )) {
      return;
    }
    try {
      await CategoryService.instance.delete(c);
    } catch (e) {
      if (context.mounted) showMsg(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _save(context),
        icon: const Icon(Icons.add),
        label: const Text('New category'),
      ),
      body: liveList(
        CatalogService.instance.categories(),
        'No categories yet.\nTap "New category" to add one.',
        (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            for (final c in list)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.category)),
                  title: Text(c.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Rename',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _save(context, c),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, c),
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

