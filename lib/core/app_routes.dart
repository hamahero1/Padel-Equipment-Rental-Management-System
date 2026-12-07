/// All named routes, e.g. Navigator.pushNamed(context, AppRoutes.cart).
class AppRoutes {
  static const login = '/login', signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const playerHome = '/player-home', search = '/search';
  static const cart = '/cart', myRentals = '/my-rentals';
  // Facility owner (Member 6: equipment, Member 7: categories & reports)
  static const ownerDashboard = '/owner';
  static const manageCategories = '/owner/categories';
  static const manageEquipment = '/owner/equipment';
  static const transactionsReport = '/owner/report';
}
