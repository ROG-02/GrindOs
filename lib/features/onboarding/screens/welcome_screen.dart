// lib/features/onboarding/screens/welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/constants.dart';
import '../../../shared/widgets/brux/brux_widget.dart';
import '../widgets/animated_tagline.dart';
import '../widgets/primary_cta_button.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              const Spacer(flex: 1),

              // BRUX mascot with entrance animation
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: const BruxWidget(
                        state: BruxState.idle,
                        size: 220,
                      ),
                    ),
                  );
                },
              ),

              AppSpacing.gapV32,

              // App name with animated reveal
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ShaderMask(
                    shaderCallback: (bounds) =>
                        AppColors.streakGradient.createShader(bounds),
                    child: Text(
                      'GRINDOS',
                      style: AppTypography.streakNumber.copyWith(
                        fontSize: 56,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              AppSpacing.gapV16,

              // Animated tagline
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: const AnimatedTagline(
                    text: 'Your body is a system. Train it.',
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // CTA Button
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: PrimaryCtaButton(
                    text: "LET'S GO",
                    onPressed: () => context.go('/onboarding/name'),
                  ),
                ),
              ),

              AppSpacing.gapV24,

              // Sign in link
              FadeTransition(
                opacity: _fadeAnimation,
                child: TextButton(
                  onPressed: () {
                    // Navigate to Supabase auth sign-in
                    // For now, this is a placeholder - a proper auth screen should be created
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Sign-in screen coming soon. Use onboarding for now.'),
                      ),
                    );
                  },
                  child: Text(
                    'Already have an account? Sign in',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),

              AppSpacing.gapV16,
            ],
          ),
        ),
      ),
    );
  }
}
