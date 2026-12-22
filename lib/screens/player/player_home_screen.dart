import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/app_routes.dart';
import '../../core/ui.dart';
import '../../providers/cart_provider.dart';
import '../../services/auth_service.dart';
import '../../services/catalog_service.dart';
import '../../widgets/equipment_widgets.dart';
import 'category_products_screen.dart';

/// Player home: categories at the top, all equipment below.
class PlayerHomeScreen extends StatelessWidget {
  const PlayerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = AuthService.instance.currentUser?.displayName ?? '';
    void go(String route) => Navigator.pushNamed(context, route);
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          AppInfo.appName,
          maxLines: 2,
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => go(AppRoutes.search),
          ),
          const CartBadgeButton(),
          PopupMenuButton(
            onSelected: (v) {
              if (v == 'rentals') return go(AppRoutes.myRentals);
              context.read<CartProvider>().clear();
              AuthService.instance.logout();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'rentals',
                child: ListTile(
                  leading: Icon(Icons.receipt_long),
                  title: Text('My rentals'),
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Log out'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello${name.isEmpty ? '' : ', $name'} 👋\n',
                  style: text.headlineSmall,
                ),
                // Looks like a search box: opens the search screen.
                InkWell(
                  onTap: () => go(AppRoutes.search),
                  child: const InputDecorator(
                    isEmpty: true, // so the hint text is shown
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search by text, voice or barcode',
                    ),
                  ),
                ),
                Text('\nCategories', style: text.titleLarge),
              ],
            ),
          ),
          SizedBox(
            height: 110,
            child: liveList(
              CatalogService.instance.categories(),
              'No categories yet.',
              (categories) => ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final c in categories)
                    InkWell(
                      onTap: () => openPage(context, CategoryProductsScreen(c)),
                      child: SizedBox(
                        width: 96,
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              child: Icon(categoryIcon(c.name), size: 32),
                            ),
                            Text(
                              c.name,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('All equipment', style: text.titleLarge),
          ),
          liveList(
            CatalogService.instance.allEquipment(),
            'No equipment yet.',
            (list) => EquipmentGrid(list),
          ),
        ],
      ),
    );
  }
}
