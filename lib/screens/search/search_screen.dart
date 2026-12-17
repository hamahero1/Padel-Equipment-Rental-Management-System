import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/ui.dart';
import '../../services/catalog_service.dart';
import '../../widgets/equipment_widgets.dart';
import '../player/equipment_details_screen.dart';
import 'barcode_scanner_screen.dart';

/// Search equipment by 1) TEXT  2) VOICE (microphone)  3) BARCODE (camera).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  final _speech = SpeechToText();
  final _all = CatalogService.instance.allEquipment();
  bool _listening = false;

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  void _setQuery(String text) => setState(
    () => _query.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    ),
  );

  // 2) VOICE: speech is turned into text and put in the search box.
  Future<void> _voice() async {
    if (_listening) return _stopListening();
    final ok = await _speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') _stopListening();
      },
      onError: (_) => _stopListening(),
    );
    if (!ok) {
      if (mounted) {
        showMsg(context, 'Voice search is not available on this device.');
      }
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(onResult: (r) => _setQuery(r.recognizedWords));
  }

  void _stopListening() {
    _speech.stop();
    if (mounted) setState(() => _listening = false);
  }

  // 3) BARCODE: scan, then open the equipment with this barcode.
  Future<void> _barcode() async {
    final code = await openPage<String>(context, const BarcodeScannerScreen());
    if (code == null) return;
    final e = await CatalogService.instance.findByBarcode(code);
    if (!mounted) return;
    if (e != null) {
      openPage(context, EquipmentDetailsScreen(e));
    } else {
      _setQuery(code);
      showMsg(context, 'No equipment found with barcode $code');
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim().toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: const [CartBadgeButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _query,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: _listening
                    ? '🎤 Listening... speak now'
                    : 'Search equipment',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (q.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _setQuery(''),
                      ),
                    IconButton(
                      tooltip: 'Search by voice',
                      icon: Icon(_listening ? Icons.mic : Icons.mic_none),
                      color: _listening ? Colors.red : null,
                      onPressed: _voice,
                    ),
                    IconButton(
                      tooltip: 'Search by barcode',
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: _barcode,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: liveList(_all, 'No equipment yet.', (all) {
              // 1) TEXT: keep items whose name, category, description or barcode match.
              final results = all.where(
                (e) =>
                    '${e.name} ${e.categoryName} ${e.description}'
                        .toLowerCase()
                        .contains(q) ||
                    e.barcode == q,
              );
              if (results.isEmpty) {
                return const Center(child: Text('No results.'));
              }
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final e in results)
                    Card(
                      child: ListTile(
                        leading: SizedBox.square(
                          dimension: 56,
                          child: EquipmentImage(e, iconSize: 28),
                        ),
                        title: Text(e.name),
                        subtitle: Text(
                          '${e.categoryName} • ${e.quantity} available',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            openPage(context, EquipmentDetailsScreen(e)),
                      ),
                    ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
