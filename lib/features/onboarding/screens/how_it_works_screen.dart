// lib/features/onboarding/screens/how_it_works_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/constants.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/feature_card.dart';

class HowItWorksScreen extends StatefulWidget {
  const HowItWorksScreen({super.key});

  @override
  State<HowItWorksScreen> createState() => _HowItWorksScreenState();
}

class _HowItWorksScreenState extends State<HowItWorksScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_FeatureData> _features = [
    _FeatureData(
      icon: Icons.local_fire_department_rounded,
      iconColor: AppColors.primary,
      title: 'BUILD YOUR STREAK',
      description:
          'Complete your daily gym session to keep your streak alive. Miss a day? Use a freeze crystal to protect it.',
      gradient: AppColors.streakGradient,
    ),
    _FeatureData(
      icon: Icons.ac_unit_rounded,
      iconColor: AppColors.freeze,
      title: 'FREEZE CRYSTALS',
      description:
          'Start with 3 crystals. They protect your streak on missed days. Earn more at milestones: 15, 20, 40, 60 days!',
      gradient: const LinearGradient(
        colors: [AppColors.freezeLight, AppColors.freeze, AppColors.freezeDark],
      ),
    ),
    _FeatureData(
      icon: Icons.weekend_rounded,
      iconColor: AppColors.complete,
      title: 'SUNDAY IS REST DAY',
      description:
          "Sundays never break your streak. Rest, recover, and come back stronger. Your streak stays safe automatically.",
      gradient: AppColors.completeGradient,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _features.length - 1) {
      _pageController.nextPage(
        duration: AppDurations.normal,
        curve: AppCurves.standard,
      );
    } else {
      context.go('/onboarding/first-day');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding/name'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildProgressDots(),
            ),

            AppSpacing.gapV24,

            // Feature cards
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _features.length,
                itemBuilder: (context, index) {
                  final feature = _features[index];
                  return Padding(
                    padding: AppSpacing.screenPadding,
                    child: FeatureCard(
                      icon: feature.icon,
                      iconColor: feature.iconColor,
                      title: feature.title,
                      description: feature.description,
                      gradient: feature.gradient,
                    ),
                  );
                },
              ),
            ),

            // Page dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_features.length, (index) {
                final isActive = index == _currentPage;
                return AnimatedContainer(
                  duration: AppDurations.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primary : AppColors.textMuted,
                    borderRadius: AppSpacing.borderRadiusFull,
                  ),
                );
              }),
            ),

            AppSpacing.gapV32,

            // CTA Button
            Padding(
              padding: AppSpacing.screenPadding,
              child: PrimaryCtaButton(
                text: _currentPage == _features.length - 1 ? "GOT IT" : 'NEXT',
                onPressed: _nextPage,
              ),
            ),

            // Skip button
            TextButton(
              onPressed: () => context.go('/onboarding/first-day'),
              child: Text(
                'Skip',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),

            AppSpacing.gapV16,
          ],
        ),
      ),
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index == 1;
        final isPast = index < 1;
        return AnimatedContainer(
          duration: AppDurations.fast,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : isPast
                    ? AppColors.complete
                    : AppColors.textMuted,
            borderRadius: AppSpacing.borderRadiusFull,
          ),
        );
      }),
    );
  }
}

class _FeatureData {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final LinearGradient gradient;

  _FeatureData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.gradient,
  });
}
