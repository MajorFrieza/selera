import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'brand.dart';

/// Layout shared by the sign-in and sign-up screens.
///
/// Wide screens: a brand panel (gradient, headline, food photos) on the left
/// and the form on the right. Phones: a slim top bar with back + logo above
/// the form.
class AuthShell extends StatelessWidget {
  final Widget child;
  final VoidCallback onBack;
  final String panelTitle;
  final String panelSubtitle;

  const AuthShell({
    super.key,
    required this.child,
    required this.onBack,
    required this.panelTitle,
    required this.panelSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 900) return _wide(context);
          return _narrow(context);
        },
      ),
    );
  }

  Widget _backButton() => IconButton(
        onPressed: onBack,
        tooltip: 'Back',
        style: IconButton.styleFrom(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.arrow_back_ios_new,
            size: 18, color: AppColors.textPrimary),
      );

  Widget _narrow(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _backButton(),
                    const Spacer(),
                    const SeleraWordmark(height: 26),
                  ],
                ),
                const SizedBox(height: 24),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wide(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.brandGradient),
            padding: const EdgeInsets.all(48),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SeleraWordmark(height: 34, onDark: true),
                  const Spacer(),
                  Text(
                    panelTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    panelSubtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 17,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Row(
                    children: [
                      FoodPhoto(BrandFood.nasiLemak, size: 132),
                      SizedBox(width: 16),
                      FoodPhoto(BrandFood.meeGoreng, size: 132),
                      SizedBox(width: 16),
                      FoodPhoto(BrandFood.tehTarik, size: 132),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          width: 540,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
                  child: _backButton(),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(56, 16, 56, 32),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
