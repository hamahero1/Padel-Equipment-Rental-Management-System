import 'package:flutter/material.dart';

/// TEMPORARY placeholder screen.
/// The team leader creates every screen as a placeholder first, so the app
/// always compiles. Each member then REPLACES their placeholder file with the
/// real screen (same file name, same class name).
class ComingSoon extends StatelessWidget {
  final String title;
  final String owner;

  const ComingSoon({super.key, required this.title, required this.owner});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction, size: 64),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Coming soon - implemented by $owner',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
