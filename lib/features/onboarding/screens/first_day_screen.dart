// lib/features/onboarding/screens/first_day_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/constants.dart';
import '../../../shared/widgets/brux/brux_widget.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/xp_badge.dart';

class FirstDayScreen extends StatefulWidget {
  const FirstDayScreen({super.key});

  @override
  State<FirstDayScreen> createState() => _FirstDayScreenState();
}

class _FirstDayScreenState extends State<FirstDayScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _getTodaySession() {
    final weekday = DateTime.now().weekday;
    switch (weekday) {
      case 1:
        return 'UPPER A — PUSH';
      case 2:
        return 'LOWER A — QUADS';
      case 3:
        return 'UPPER B — PULL';
      case 4:
        return 'LOWER B — POSTERIOR';
      case 5:
        return 'UPPER C — SHOULDERS';
      case 6:
        return 'LOWER C — GLUTES';
      case 7:
        return 'REST DAY';
      default:
        return 'UPPER A — PUSH';
    }
  }

  BruxState _getTodayBruxState() {
    final weekday = DateTime.now().weekday;
    switch (weekday) {
      case 1:
        return BruxState.upperA;
      case 2:
        return BruxState.lowerA;
      case 3:
        return BruxState.upperB;
      case 4:
        return BruxState.lowerB;
      case 5:
        return BruxState.upperC;
      case 6:
        return BruxState.lowerC;
      case 7:
        return BruxState.sunday;
      default:
        return BruxState.upperA;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSunday = DateTime.now().weekday == 7;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              children: [
                const Spacer(),

                // XP badge
                const XpBadge(xp: 0, showPlus: false),

                AppSpacing.gapV24,

                // BRUX in session pose
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: BruxWidget(
                        state: _getTodayBruxState(),
                        size: 200,
                      ),
                    );
                  },
                ),

                AppSpacing.gapV32,

                // Progress dots
                _buildProgressDots(),

                AppSpacing.gapV24,

                // Today's session
                Text(
                  isSunday ? "IT'S REST DAY!" : "TODAY'S SESSION",
                  style: AppTypography.label.copyWith(
                    color: AppColors.textMuted,
                    letterSpacing: 2,
                  ),
                ),

                AppSpacing.gapV8,

                ShaderMask(
                  shaderCallback: (bounds) {
                    return (isSunday
                            ? AppColors.completeGradient
                            : AppColors.primaryGradient)
                        .createShader(bounds);
                  },
                  child: Text(
                    _getTodaySession(),
                    style: AppTypography.sessionTitle.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                AppSpacing.gapV16,

                Text(
                  isSunday
                      ? 'Take today to recover. Your streak is safe.'
                      : 'Complete this workout to start your streak!',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const Spacer(flex: 2),

                // Stats preview
                _buildStatsPreview(),

                AppSpacing.gapV32,

                // CTA Button
                PrimaryCtaButton(
                  text: isSunday ? 'START TOMORROW' : 'START TRAINING',
                  onPressed: () => context.go('/home'),
                  icon: isSunday
                      ? Icons.bedtime_rounded
                      : Icons.fitness_center_rounded,
                ),

                AppSpacing.gapV32,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index == 3;
        final isPast = index < 3;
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

  Widget _buildStatsPreview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLG,
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.primary,
            value: '0',
            label: 'Streak',
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.border,
          ),
          _StatItem(
            icon: Icons.ac_unit_rounded,
            iconColor: AppColors.freeze,
            value: '3',
            label: 'Freezes',
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.border,
          ),
          _StatItem(
            icon: Icons.star_rounded,
            iconColor: AppColors.xp,
            value: '0',
            label: 'XP',
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 24),
        AppSpacing.gapV4,
        Text(
          value,
          style: AppTypography.cardTitle.copyWith(fontSize: 20),
        ),
        Text(
          label,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}
