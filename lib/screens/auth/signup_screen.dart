import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/ui.dart';
import '../../core/validators.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _email = TextEditingController();
  final _phone = TextEditingController(), _birthText = TextEditingController();
  final _password = TextEditingController(), _confirm = TextEditingController();
  DateTime? _birthDate;
  bool _hidePassword = true, _loading = false;

  /// Calendar to pick the birthdate.
  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: now,
      helpText: 'Select your birthdate',
    );
    if (picked == null) return;
    _birthDate = picked;
    _birthText.text = Fmt.date(picked);
  }

  Future<void> _signUp() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = AppUser(
        uid: '',
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        birthDate: _birthDate,
      );
      await AuthService.instance.signUp(user, _password.text);
      // Back to AuthGate, which now shows the player home.
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (mounted) showMsg(context, AuthService.errorMessage(e));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            field(
              _name,
              'Full name',
              icon: Icons.person_outline,
              words: true,
              validator: (v) => Validators.required(v, 'Name'),
            ),
            gap,
            field(
              _email,
              'Email',
              icon: Icons.email_outlined,
              type: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            gap,
            field(
              _phone,
              'Phone',
              icon: Icons.phone_outlined,
              type: TextInputType.phone,
              validator: Validators.phone,
            ),
            gap,
            field(
              _birthText,
              'Birthdate',
              icon: Icons.cake_outlined,
              onTap: _pickBirthDate, // read only: opens the calendar
              suffix: const Icon(Icons.calendar_month),
              validator: (_) =>
                  _birthDate == null ? 'Please pick your birthdate' : null,
            ),
            gap,
            field(
              _password,
              'Password',
              icon: Icons.lock_outline,
              obscure: _hidePassword,
              validator: Validators.password,
              suffix: IconButton(
                icon: Icon(
                  _hidePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
              ),
            ),
            gap,
            field(
              _confirm,
              'Confirm password',
              icon: Icons.lock_outline,
              obscure: _hidePassword,
              validator: (v) =>
                  v != _password.text ? 'Passwords do not match' : null,
            ),
            gap,
            busyButton(_loading, 'Sign up', _signUp),
          ],
        ),
      ),
    );
  }
}
