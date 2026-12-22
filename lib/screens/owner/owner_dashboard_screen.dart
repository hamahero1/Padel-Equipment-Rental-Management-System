import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/ui.dart';
import '../../services/catalog_service.dart';
import '../../services/report_service.dart';

/// Home screen of the facility owner: numbers for today + menu.
class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Card with a live number (how many items the stream has).
    Widget stat(IconData icon, String label, Stream<List> stream) => Expanded(
      child: Card(
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: StreamBuilder(
            stream: stream,
            builder: (_, s) => Column(
              children: [
                Icon(icon),
                Text(
                  s.hasData ? '${s.data!.length}' : '-',
                  style: theme.textTheme.headlineSmall?.merge(bold),
                ),
                Text(label, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
    Widget menu(IconData icon, String title, String subtitle, String route) =>
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Icon(icon)),
            title: Text(title, style: bold),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, route),
          ),
        );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner dashboard'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Today at a glance', style: theme.textTheme.titleLarge),
          Row(
            children: [
              stat(
                Icons.category,
                'Categories',
                CatalogService.instance.categories(),
              ),
              stat(
                Icons.sports_tennis,
                'Equipment',
                CatalogService.instance.allEquipment(),
              ),
              stat(
                Icons.receipt_long,
                'Rentals today',
                ReportService.instance.rentedOn(DateTime.now()),
              ),
            ],
          ),
          Text('\nManage', style: theme.textTheme.titleLarge),
          menu(
            Icons.category_outlined,
            'Categories',
            'Create, rename and delete categories',
            AppRoutes.manageCategories,
          ),
          menu(
            Icons.inventory_2_outlined,
            'Equipment',
            'Add / edit / delete equipment, price and quantity',
            AppRoutes.manageEquipment,
          ),
          menu(
            Icons.assessment_outlined,
            'Transactions report',
            'Rentals and returns on a specific date',
            AppRoutes.transactionsReport,
          ),
        ],
      ),
    );
  }
}
