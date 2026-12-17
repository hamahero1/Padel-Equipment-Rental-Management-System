import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../core/app_routes.dart';
import '../../core/ui.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(), _password = TextEditingController();
  bool _rememberMe = true, _hidePassword = true, _loading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill the email saved by "remember me".
    AuthService.instance.savedEmail().then((e) => _email.text = e ?? '');
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // On success AuthGate shows the right home screen by itself.
      await AuthService.instance.login(
        _email.text,
        _password.text,
        _rememberMe,
      );
    } catch (e) {
      if (mounted) showMsg(context, AuthService.errorMessage(e));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void go(String route) => Navigator.pushNamed(context, route);
    return Scaffold(
      body: Center(
        child: Form(
          key: _form,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Icon(
                Icons.sports_tennis,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              Text(
                AppInfo.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.merge(bold),
              ),
              const Text(
                'Log in to rent your equipment\n',
                textAlign: TextAlign.center,
              ),
              // "admin" is accepted as the facility owner's username.
              field(
                _email,
                'Email (or admin)',
                icon: Icons.email_outlined,
                type: TextInputType.emailAddress,
                validator: (v) =>
                    v?.trim().toLowerCase() == AuthService.adminUsername
                    ? null
                    : Validators.email(v),
              ),
              gap,
              field(
                _password,
                'Password',
                icon: Icons.lock_outline,
                obscure: _hidePassword,
                validator: (v) => Validators.required(v, 'Password'),
                suffix: IconButton(
                  icon: Icon(
                    _hidePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (v) => setState(() => _rememberMe = v!),
                  ),
                  const Text('Remember me'),
                  const Spacer(),
                  TextButton(
                    onPressed: () => go(AppRoutes.forgotPassword),
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
              gap,
              busyButton(_loading, 'Log in', _login),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                    onPressed: () => go(AppRoutes.signup),
                    child: const Text('Sign up'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
