import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grindos/core/design_system.dart';
import 'package:grindos/providers/coach_provider.dart';

class CoachScreen extends ConsumerWidget {
  const CoachScreen({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(coachProvider);
    final notifier = ref.read(coachProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'Coach',
          style: AppTextStyles.screenTitle,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: CoachCategory.values.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final category = CoachCategory.values[index];
                  final isSelected = category == state.selected;

                  return ChoiceChip(
                    selected: isSelected,
                    onSelected: (_) => notifier.loadCategory(category),
                    backgroundColor: AppColors.elevated,
                    selectedColor: AppColors.primary,
                    side: BorderSide.none,
                    label: Text(
                      category.title,
                      style: AppTextStyles.labelText.copyWith(
                        color: isSelected
                            ? AppColors.background
                            : AppColors.textPrimary,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _CoachContent(
                state: state,
                onRetry: notifier.retry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoachContent extends StatelessWidget {
  const _CoachContent({
    required this.state,
    required this.onRetry,
  });

  final CoachState state;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.responseState == CoachResponseState.loading) {
      return const _ShimmerCard();
    }

    if (state.responseState == CoachResponseState.error) {
      return _ErrorCard(
        message: state.errorMessage ?? 'Unknown coach error',
        onRetry: onRetry,
      );
    }

    return _ResponseCard(state: state);
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({required this.state});

  final CoachState state;

  @override
  Widget build(BuildContext context) {
    final text = state.responseText ?? 'No analysis available yet.';
    final showCached = state.responseState == CoachResponseState.cached;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showCached)
              _InfoChip(
                label: 'Cached ${state.cachedDaysAgo ?? 0} days ago',
                textColor: AppColors.textMuted,
                borderColor: AppColors.textMuted.withValues(alpha: 0.35),
              )
            else
              const _InfoChip(
                label: 'Just updated',
                textColor: AppColors.complete,
                borderColor: AppColors.complete,
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              text,
              style:
                  AppTextStyles.bodyText.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.textColor,
    required this.borderColor,
  });

  final String label;
  final Color textColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.elevated,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelText.copyWith(color: textColor),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.45)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style:
                AppTextStyles.bodyText.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: Text(
              'Retry',
              style: AppTextStyles.buttonText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatefulWidget {
  const _ShimmerCard();

  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(widthFactor: 0.35),
              const SizedBox(height: AppSpacing.md),
              _line(widthFactor: 0.92),
              const SizedBox(height: AppSpacing.sm),
              _line(widthFactor: 0.80),
              const SizedBox(height: AppSpacing.sm),
              _line(widthFactor: 0.68),
            ],
          ),
        );
      },
    );
  }

  Widget _line({required double widthFactor}) {
    final shimmerStrength =
        (0.22 + (_controller.value * 0.28)).clamp(0.22, 0.50);

    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 14,
        decoration: BoxDecoration(
          color: AppColors.elevated.withValues(alpha: shimmerStrength),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}
