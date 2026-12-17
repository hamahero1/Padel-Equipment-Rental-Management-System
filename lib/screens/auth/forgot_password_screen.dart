import 'package:flutter/material.dart';

import '../../core/ui.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';

/// Sends a "reset your password" email with Firebase Auth.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false, _sent = false;

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendPasswordReset(_email.text);
      _sent = true;
    } catch (e) {
      if (mounted) showMsg(context, AuthService.errorMessage(e));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: _sent
              ? [
                  Icon(Icons.mark_email_read, size: 80, color: color),
                  Text(
                    '\nWe sent a password reset link to\n${_email.text.trim()}\n\n'
                    'Open the email, choose a new password, then log in.\n',
                    textAlign: TextAlign.center,
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to login'),
                  ),
                ]
              : [
                  Icon(Icons.lock_reset, size: 80, color: color),
                  const Text(
                    '\nEnter the email of your account and we will send '
                    'you a link to reset your password.\n',
                    textAlign: TextAlign.center,
                  ),
                  field(
                    _email,
                    'Email',
                    icon: Icons.email_outlined,
                    type: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  gap,
                  busyButton(_loading, 'Send reset link', _send),
                ],
        ),
      ),
    );
  }
}
