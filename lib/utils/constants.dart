class AppConstants {
  // App info
  static const String appName = 'selera';
  static const String appTagline = 'Campus food, ready when you are.';
  static const String appVersion = '1.0.0';

  // User roles
  static const String roleCustomer = 'customer';
  static const String roleSeller = 'seller';

  // Order statuses
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusPreparing = 'preparing';
  static const String statusReady = 'ready';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // Firebase DB paths
  static const String usersPath = 'users';
  static const String sellersPath = 'sellers';
  static const String menuItemsPath = 'menuItems';
  static const String ordersPath = 'orders';

  // Cuisine types (for stall filter)
  static const List<String> cuisineTypes = [
    'All',
    'Malay',
    'Chinese',
    'Indian',
    'Western',
    'Japanese',
  ];

  // Menu categories
  static const List<String> menuCategories = [
    'All',
    'Rice',
    'Noodles',
    'Bread & Pastry',
    'Drinks',
    'Snacks',
    'Desserts',
    'Others',
  ];

  // Public demo accounts (shown on the login screen for people trying the
  // live web demo). Created and reset by firebase-tests/seed_demo.js.
  // example.com is a reserved domain, so nobody can receive mail for these.
  static const String demoCustomerEmail = 'demo.customer@example.com';
  static const String demoSellerEmail = 'demo.seller@example.com';
  static const String demoPassword = 'FoodHubDemo2026';
  // UID of the demo seller account ("Demo Kopitiam"). The demo customer only
  // sees this stall, and real customers never see it. seed_demo.js checks
  // that this still matches the demo seller account.
  static const String demoSellerUid = 'UH00P7kB3Xho6RcJrUzoH7jVOiC2';

  // Pickup code prefix
  static const String pickupPrefix = 'SL';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxMenuItemNameLength = 60;
  static const double maxMenuItemPrice = 999.99;

  // UI
  static const double defaultPadding = 16.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
}
