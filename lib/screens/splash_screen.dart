import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/brand.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    // On the web, web/index.html already shows an identical loading screen
    // while the app downloads, so appear fully drawn instead of animating in
    // again. On phones the splash is the first thing users see, so animate.
    if (kIsWeb) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    _navigate();
  }

  Future<void>? _imagesReady;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Start loading the logo and the welcome/sign-in food photos while the
    // splash is showing, so those pages never appear with empty image tiles.
    _imagesReady ??= Future.wait([
      for (final asset in const [
        'assets/images/selera_mark.png',
        BrandFood.nasiLemak,
        BrandFood.laksa,
        BrandFood.tehTarik,
        BrandFood.meeGoreng,
      ])
        precacheImage(AssetImage(asset), context),
    ]);
  }

  Future<void> _navigate() async {
    await Future.wait([
      // A short minimum on phones so the logo animation can finish. The web
      // has already shown its loading screen for the whole download.
      Future.delayed(kIsWeb ? Duration.zero : const Duration(seconds: 2)),
      // On a slow connection, wait a little longer for the images, but never
      // hold the user on the splash screen for more than a few seconds.
      Future<void>(() => _imagesReady ?? Future<void>.value())
          .timeout(const Duration(seconds: 5), onTimeout: () {})
          .catchError((_) {}),
    ]);
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();

    // Wait for auth state to resolve (not initial/loading)
    int tries = 0;
    while (authProvider.status == AuthStatus.initial ||
        authProvider.status == AuthStatus.loading) {
      await Future.delayed(const Duration(milliseconds: 200));
      tries++;
      if (tries > 20) break; // safety cap
    }

    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      if (authProvider.isCustomer) {
        Navigator.of(context).pushReplacementNamed('/customer/home');
      } else {
        Navigator.of(context).pushReplacementNamed('/seller/home');
      }
    } else {
      Navigator.of(context).pushReplacementNamed('/welcome');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SeleraIconTile(size: 104),
                  const SizedBox(height: 24),
                  const Text(
                    AppConstants.appName,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppConstants.appTagline,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      color: Colors.white.withValues(alpha: 0.7),
                      strokeWidth: 2.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
