import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../owner/owner_dashboard_screen.dart';
import '../player/player_home_screen.dart';
import 'login_screen.dart';

/// First screen: Login (nobody logged in), Owner dashboard (role "owner")
/// or Player home.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = AuthService.instance;
  late final _startup = _auth.applyRememberMeOnStartup();

  @override
  Widget build(BuildContext context) {
    const loading = Scaffold(body: Center(child: CircularProgressIndicator()));
    return FutureBuilder(
      future: _startup,
      builder: (_, start) => start.connectionState != ConnectionState.done
          ? loading
          : StreamBuilder(
              stream: _auth.authChanges(),
              builder: (_, user) {
                if (user.connectionState == ConnectionState.waiting) {
                  return loading;
                }
                if (user.data == null) return const LoginScreen();
                return StreamBuilder(
                  stream: _auth.profileStream(user.data!.uid),
                  builder: (_, profile) =>
                      profile.connectionState == ConnectionState.waiting
                      ? loading
                      : profile.data?.isOwner == true
                      ? const OwnerDashboardScreen()
                      : const PlayerHomeScreen(),
                );
              },
            ),
    );
  }
}
