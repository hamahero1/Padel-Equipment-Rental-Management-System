import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/ui.dart';
import '../../models/rental.dart';
import '../../services/auth_service.dart';
import '../../services/rental_service.dart';

/// History of the logged in player's rentals.
class MyRentalsScreen extends StatelessWidget {
  const MyRentalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('My rentals')),
      body: liveList(
        RentalService.instance.rentalsOfUser(uid),
        'No rentals yet.',
        (list) => ListView(
          padding: const EdgeInsets.all(16),
          children: [for (final r in list) RentalCard(r)],
        ),
      ),
    );
  }
}

/// Card that shows one rental. Also used by the owner report (Member 7).
class RentalCard extends StatelessWidget {
  final Rental rental;
  final bool showCustomer;
  final Widget? action;

  const RentalCard(
    this.rental, {
    super.key,
    this.showCustomer = false,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final r = rental;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(Fmt.dateTime(r.rentDate), style: bold)),
                Chip(
                  label: Text(r.isReturned ? 'Returned' : 'Rented'),
                  backgroundColor: r.isReturned
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                ),
              ],
            ),
            if (showCustomer) Text('${r.userName}  (${r.userEmail})'),
            const Divider(),
            for (final i in r.items)
              Text(
                '${i.quantity} x ${i.name}   ${Fmt.money(i.pricePerHour * i.quantity)}/h',
              ),
            const Divider(),
            Row(
              children: [
                Text('${r.hours} hour(s)'),
                const Spacer(),
                Text(
                  'Total: ${Fmt.money(r.total)}',
                  style: theme.textTheme.titleMedium?.merge(bold),
                ),
              ],
            ),
            if (r.returnDate != null)
              Text('Returned on ${Fmt.dateTime(r.returnDate!)}'),
            if (action != null)
              Align(alignment: Alignment.centerRight, child: action),
          ],
        ),
      ),
    );
  }
}
