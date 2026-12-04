import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'models/menu_item_model.dart';
import 'models/order_model.dart';
import 'models/seller_model.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart';

// ── Entry ────────────────────────────────────────────────────────────────────
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

// ── Auth screens ─────────────────────────────────────────────────────────────
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

// ── Customer scaffold & screens ───────────────────────────────────────────────
import 'screens/customer/customer_scaffold.dart';
import 'screens/customer/search_screen.dart';
import 'screens/customer/stall_menu_screen.dart';
import 'screens/customer/food_item_detail_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/order_tracking_screen.dart';

// ── Seller scaffold & screens ─────────────────────────────────────────────────
import 'screens/seller/seller_scaffold.dart';
import 'screens/seller/add_edit_menu_item_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.init();
  runApp(const SeleraApp());
}

class SeleraApp extends StatelessWidget {
  const SeleraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Selera',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // Always start at the splash screen, even when the browser URL points
        // at a deeper route (page refresh or shared link). The splash screen
        // then routes the user based on their sign-in state.
        onGenerateInitialRoutes: (_) => [_splashRoute()],
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  static Route<dynamic> _splashRoute() => MaterialPageRoute(
        settings: const RouteSettings(name: '/'),
        builder: (_) => const SplashScreen(),
      );

  /// Builds named routes. On the web, routes can be opened without the
  /// arguments or sign-in they expect (browser forward button, edited URL),
  /// so those cases fall back to the splash screen instead of crashing.
  static Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final signedIn = FirebaseAuth.instance.currentUser != null;

    Widget? page;
    switch (settings.name) {
      // Entry
      case '/welcome':
        page = const WelcomeScreen();
      // Unified auth
      case '/login':
        page = const LoginScreen();
      case '/register':
        page = const RegisterScreen();

      // Customer main scaffold (home, search, cart, orders, profile)
      case '/customer/home':
        if (signedIn) page = const CustomerScaffold();
      // Customer detail screens (pushed on top of scaffold)
      case '/customer/search':
        if (signedIn) page = const SearchScreen();
      case '/customer/menu':
        if (signedIn && args is SellerModel) page = const StallMenuScreen();
      case '/customer/item':
        if (signedIn && args is MenuItemModel) {
          page = const FoodItemDetailScreen();
        }
      case '/customer/cart':
        if (signedIn) page = const CartScreen();
      case '/customer/order-tracking':
        if (signedIn && args is OrderModel) page = const OrderTrackingScreen();

      // Seller main scaffold (dashboard, orders, menu, settings)
      case '/seller/home':
        if (signedIn) page = const SellerScaffold();
      // Seller detail screens (pushed on top of scaffold)
      case '/seller/menu/add':
        // A MenuItemModel argument means "edit"; anything else (callers pass
        // nothing or an empty map) means "add new", so no type check here.
        if (signedIn) page = const AddEditMenuItemScreen();
    }

    if (page == null) return _splashRoute();
    final screen = page;
    return MaterialPageRoute(settings: settings, builder: (_) => screen);
  }
}
