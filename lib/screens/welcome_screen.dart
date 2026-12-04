import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../widgets/brand.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _animated(Widget child) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: child),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 900
            ? _buildDesktop(context)
            : _buildMobile(context),
      ),
    );
  }

  // ── Phone ────────────────────────────────────────────────────────────────

  Widget _buildMobile(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: _animated(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: SeleraWordmark(height: 30),
              ),
              const SizedBox(height: 20),
              const _HeroCard(),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Expanded(
                    child: _FeatureTile(
                      icon: Icons.schedule_rounded,
                      title: 'Order ahead',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _FeatureTile(
                      icon: Icons.track_changes_rounded,
                      title: 'Live status',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _FeatureTile(
                      icon: Icons.storefront_rounded,
                      title: 'Easy pickup',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _AuthButtons(context: context),
              const SizedBox(height: 18),
              const _Footer(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Desktop / wide web ───────────────────────────────────────────────────

  Widget _buildDesktop(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.brandGradient),
            padding: const EdgeInsets.fromLTRB(56, 40, 56, 40),
            child: SafeArea(
              child: _animated(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SeleraWordmark(height: 36, onDark: true),
                    const Spacer(),
                    const _Eyebrow(onDark: true),
                    const SizedBox(height: 18),
                    const Text(
                      'Hungry between\nclasses?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 60,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Skip the queue. Order from your favourite UNIMAS\n'
                      'stalls and pick up when your lecture ends.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 18,
                        height: 1.5,
                      ),
                    ),
                    const Spacer(),
                    const _FoodStack(size: 190),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 520,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 56),
                child: _animated(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Selamat datang 👋',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your campus food,\nwithout the wait.',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const _FeatureRow(
                        icon: Icons.schedule_rounded,
                        title: 'Order ahead',
                        subtitle: 'Place your order before you leave class.',
                      ),
                      const SizedBox(height: 16),
                      const _FeatureRow(
                        icon: Icons.track_changes_rounded,
                        title: 'Live order status',
                        subtitle: 'See when the stall confirms and finishes.',
                      ),
                      const SizedBox(height: 16),
                      const _FeatureRow(
                        icon: Icons.storefront_rounded,
                        title: 'Pick up on campus',
                        subtitle: 'Collect from UNIMAS stalls with a code.',
                      ),
                      const SizedBox(height: 36),
                      _AuthButtons(context: context),
                      const SizedBox(height: 22),
                      const _Footer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Pieces ─────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow(onDark: true),
          const SizedBox(height: 14),
          const Text(
            'Hungry between\nclasses?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.08,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Skip the queue. Order now, pick up when your lecture ends.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          const Center(child: _FoodStack(size: 118)),
        ],
      ),
    );
  }
}

/// Three overlapping, slightly rotated dish photos.
class _FoodStack extends StatelessWidget {
  final double size;
  const _FoodStack({required this.size});

  @override
  Widget build(BuildContext context) {
    final offset = size * 0.72;
    return SizedBox(
      width: size + offset * 2,
      height: size * 1.12,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: size * 0.12,
            child: Transform.rotate(
              angle: -0.12,
              child: FoodPhoto(BrandFood.laksa, size: size),
            ),
          ),
          Positioned(
            left: offset * 2,
            top: size * 0.12,
            child: Transform.rotate(
              angle: 0.12,
              child: FoodPhoto(BrandFood.tehTarik, size: size),
            ),
          ),
          Positioned(
            left: offset,
            top: 0,
            child: FoodPhoto(BrandFood.nasiLemak, size: size),
          ),
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final bool onDark;
  const _Eyebrow({this.onDark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.18)
            : AppColors.accentSoft,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        'For UNIMAS students & staff',
        style: TextStyle(
          color: onDark ? Colors.white : AppColors.accent,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  const _FeatureTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.accent, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthButtons extends StatelessWidget {
  final BuildContext context;
  const _AuthButtons({required this.context});

  @override
  Widget build(BuildContext _) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: shape,
            ),
            child: const Text(
              'Get Started',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 54,
          child: OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/register'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
              shape: shape,
            ),
            child: const Text(
              'Create an account',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Part of the UNIMAS Smart Campus Initiative',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.textHint, fontSize: 12),
    );
  }
}
