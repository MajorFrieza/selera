import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';

/// Selera brand pieces shared by the splash, welcome, auth and app shells.

/// The "S" flame mark on its own (transparent background).
class SeleraMark extends StatelessWidget {
  final double size;
  const SeleraMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/selera_mark.png',
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          'S',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.55,
          ),
        ),
      ),
    );
  }
}

/// The mark next to the lowercase "selera" wordmark, for headers and nav.
class SeleraWordmark extends StatelessWidget {
  final double height;

  /// Light version for use on the maroon/orange brand gradient.
  final bool onDark;
  final String? suffix;

  const SeleraWordmark({
    super.key,
    this.height = 32,
    this.onDark = false,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = onDark ? Colors.white : AppColors.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onDark)
          // The maroon "S" disappears on maroon, so sit it on a white chip.
          Container(
            padding: EdgeInsets.all(height * 0.14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(height * 0.3),
            ),
            child: SeleraMark(size: height * 0.72),
          )
        else
          SeleraMark(size: height),
        SizedBox(width: height * 0.25),
        Text(
          AppConstants.appName,
          style: TextStyle(
            color: textColor,
            fontSize: height * 0.72,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            height: 1,
          ),
        ),
        if (suffix != null) ...[
          SizedBox(width: height * 0.2),
          Padding(
            padding: EdgeInsets.only(top: height * 0.12),
            child: Text(
              suffix!,
              style: TextStyle(
                color: onDark
                    ? Colors.white.withValues(alpha: 0.8)
                    : AppColors.accent,
                fontSize: height * 0.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Square app-icon style tile: the mark on white with rounded corners.
class SeleraIconTile extends StatelessWidget {
  final double size;
  const SeleraIconTile({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: SeleraMark(size: size * 0.68),
    );
  }
}

/// Food photos bundled with the app for the welcome and sign-in screens.
class BrandFood {
  static const nasiLemak = 'assets/images/food/nasi-lemak.jpg';
  static const laksa = 'assets/images/food/laksa-sarawak.jpg';
  static const tehTarik = 'assets/images/food/teh-tarik.jpg';
  static const meeGoreng = 'assets/images/food/mee-goreng-mamak.jpg';
}

/// A rounded food photo with a soft shadow.
class FoodPhoto extends StatelessWidget {
  final String asset;
  final double size;
  final double radius;
  const FoodPhoto(this.asset, {super.key, this.size = 120, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(asset, fit: BoxFit.cover),
      ),
    );
  }
}
