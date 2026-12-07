import 'package:flutter/material.dart';

// Small UI helpers shared by all screens, so the same code is not repeated.

const gap = SizedBox(height: 14);
const bold = TextStyle(fontWeight: FontWeight.bold);

/// Shows a message at the bottom of the screen.
void showMsg(BuildContext context, Object msg) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(content: Text('$msg'.replaceFirst('Exception: ', ''))),
  );

/// Opens a screen and returns its result.
Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));

/// Dialog with Cancel / [ok] buttons. If [content] has form fields they must
/// be valid. Returns true when the user pressed [ok].
Future<bool> ask(
  BuildContext context,
  String title,
  Widget content, [
  String ok = 'Confirm',
]) async {
  final form = GlobalKey<FormState>();
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(key: form, child: content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(ctx, true);
          },
          child: Text(ok),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Live list from Firestore: spinner, error, [empty] text, or [builder].
Widget liveList<T>(
  Stream<List<T>> stream,
  String empty,
  Widget Function(List<T> list) builder,
) => StreamBuilder<List<T>>(
  stream: stream,
  builder: (context, snap) {
    if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
    if (snap.data!.isEmpty) {
      return Center(child: Text(empty, textAlign: TextAlign.center));
    }
    return builder(snap.data!);
  },
);

/// Text field used by all the forms.
Widget field(
  TextEditingController controller,
  String label, {
  IconData? icon,
  String? Function(String?)? validator,
  TextInputType? type,
  bool obscure = false,
  bool words = false,
  Widget? suffix,
  VoidCallback? onTap,
  int maxLines = 1,
}) => TextFormField(
  controller: controller,
  keyboardType: type,
  obscureText: obscure,
  maxLines: maxLines,
  readOnly: onTap != null,
  onTap: onTap,
  textCapitalization: words
      ? TextCapitalization.words
      : TextCapitalization.none,
  decoration: InputDecoration(
    labelText: label,
    prefixIcon: icon == null ? null : Icon(icon),
    suffixIcon: suffix,
  ),
  validator: validator,
);

/// Main button that shows a small spinner while [busy].
Widget busyButton(bool busy, String text, VoidCallback onPressed) =>
    FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(text),
    );
