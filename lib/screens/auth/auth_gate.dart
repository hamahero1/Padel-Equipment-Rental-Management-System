import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../widgets/coming_soon.dart';

// PLACEHOLDER - will be replaced by Member 2 (Auth).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(title: AppInfo.appName, owner: 'Member 2 (Auth)');
}
