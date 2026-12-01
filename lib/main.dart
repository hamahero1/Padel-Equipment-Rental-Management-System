import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_info.dart';
import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/cart/my_rentals_screen.dart';
import 'screens/owner/manage_categories_screen.dart';
import 'screens/owner/manage_equipment_screen.dart';
import 'screens/owner/owner_dashboard_screen.dart';
import 'screens/owner/transactions_report_screen.dart';
import 'screens/player/player_home_screen.dart';
import 'screens/search/search_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PadelRentalApp());
}

class PadelRentalApp extends StatelessWidget {
  const PadelRentalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: MaterialApp(
        title: AppInfo.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // AuthGate decides: Login screen, Player home or Owner dashboard.
        home: const AuthGate(),
        routes: {
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.signup: (_) => const SignupScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
          AppRoutes.playerHome: (_) => const PlayerHomeScreen(),
          AppRoutes.search: (_) => const SearchScreen(),
          AppRoutes.cart: (_) => const CartScreen(),
          AppRoutes.myRentals: (_) => const MyRentalsScreen(),
          AppRoutes.ownerDashboard: (_) => const OwnerDashboardScreen(),
          AppRoutes.manageCategories: (_) => const ManageCategoriesScreen(),
          AppRoutes.manageEquipment: (_) => const ManageEquipmentScreen(),
          AppRoutes.transactionsReport: (_) =>
              const TransactionsReportScreen(),
        },
      ),
    );
  }
}
