import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/ui.dart';
import '../../models/rental.dart';
import '../../services/report_service.dart';

/// Owner: rentals and returns made on one date.
class TransactionsReportScreen extends StatefulWidget {
  const TransactionsReportScreen({super.key});

  @override
  State<TransactionsReportScreen> createState() =>
      _TransactionsReportScreenState();
}

class _TransactionsReportScreenState extends State<TransactionsReportScreen> {
  DateTime _day = DateTime.now();

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Report date',
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _markReturned(Rental r) async {
    try {
      await ReportService.instance.markReturned(r);
      if (mounted) showMsg(context, 'Marked as returned');
    } catch (e) {
      if (mounted) showMsg(context, e);
    }
  }

  /// One tab: totals at the top, then one card per rental.
  Widget _report(
    Stream<List<Rental>> stream,
    String label, {
    bool canReturn = false,
  }) {
    final big = Theme.of(context).textTheme.titleLarge?.merge(bold);
    Widget total(String name, String value) => Column(
      children: [
        Text(value, style: big),
        Text(name),
      ],
    );
    return liveList(stream, 'No ${label.toLowerCase()} on this date.', (list) {
      final pieces = list.fold(0, (s, r) => s + r.piecesCount);
      final amount = list.fold(0.0, (s, r) => s + r.total);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  total(label, '${list.length}'),
                  total('Pieces', '$pieces'),
                  total('Amount', Fmt.money(amount)),
                ],
              ),
            ),
          ),
          for (final r in list)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.userName, style: bold),
                    Text(r.userEmail),
                    for (final i in r.items) Text('${i.quantity} x ${i.name}'),
                    Text('${r.hours} hour(s) - ${Fmt.money(r.total)}'),
                    Text('Rented: ${Fmt.dateTime(r.rentDate)}'),
                    if (r.returnDate != null)
                      Text('Returned: ${Fmt.dateTime(r.returnDate!)}'),
                    if (canReturn && !r.isReturned)
                      FilledButton.tonalIcon(
                        onPressed: () => _markReturned(r),
                        icon: const Icon(Icons.assignment_return),
                        label: const Text('Mark as returned'),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transactions report'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.outbox), text: 'Rentals'),
              Tab(icon: Icon(Icons.move_to_inbox), text: 'Returns'),
            ],
          ),
        ),
        body: Column(
          children: [
            ListTile(
              tileColor: Theme.of(context).colorScheme.primaryContainer,
              leading: const Icon(Icons.calendar_month),
              title: Text(Fmt.date(_day), style: bold),
              subtitle: const Text('Tap to choose another date'),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickDay,
            ),
            Expanded(
              child: TabBarView(
                key: ValueKey(_day), // new date = new lists
                children: [
                  _report(
                    ReportService.instance.rentedOn(_day),
                    'Rentals',
                    canReturn: true,
                  ),
                  _report(ReportService.instance.returnedOn(_day), 'Returns'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
