/// All named routes of the app in one place.
/// Use them like: Navigator.pushNamed(context, AppRoutes.cart);
class AppRoutes {
  AppRoutes._();

  // Auth (Member 2)
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';

  // Player (Members 3, 4, 5)
  static const playerHome = '/player-home';
  static const search = '/search';
  static const cart = '/cart';
  static const myRentals = '/my-rentals';

  // Facility owner (Member 6)
  static const ownerDashboard = '/owner';
  static const manageCategories = '/owner/categories';
  static const manageEquipment = '/owner/equipment';
  static const transactionsReport = '/owner/report';
}
