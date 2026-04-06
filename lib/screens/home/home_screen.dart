import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grindos/core/design_system.dart';
import 'package:grindos/features/home/providers/home_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _quoteRevealStage = 0;

  static const List<({String quote, String author})> _quotes = [
    (
      quote: 'Discipline is keeping a promise to your future self.',
      author: 'Unknown',
    ),
    (
      quote: 'Small reps done daily become visible power.',
      author: 'GrindOS',
    ),
    (
      quote: 'You do not rise to goals, you sink to systems.',
      author: 'James Clear',
    ),
    (
      quote: 'Do not count days. Make every day count.',
      author: 'Muhammad Ali',
    ),
    (
      quote: 'The work you avoid is usually the work you need.',
      author: 'Unknown',
    ),
    (
      quote: 'Strength is built when motivation is absent and action stays.',
      author: 'GrindOS',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final usableHeight =
                constraints.maxHeight - 56 - AppSpacing.bottomNavHeight;
            final heroHeight = (usableHeight * 0.40).clamp(180.0, 320.0);
            final quote = _quotes[DateTime.now().day % _quotes.length];

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                      streak: state.currentStreak,
                      freezeCount: state.freezeCount),
                  SizedBox(
                    height: heroHeight,
                    child: _HeroZone(
                      sessionName: state.todaySessionType == 'rest'
                          ? 'Rest Day'
                          : state.todaySessionName,
                      displayName: state.displayName,
                      focusGoal: state.primaryGoalLabel,
                    ),
                  ),
                  _WorkoutCard(
                    sessionLabel: state.todaySessionType,
                    sessionName: state.todaySessionName,
                    sessionColor: _sessionColor(state.todaySessionType),
                    onTap: () => _handleWorkoutCardTap(context, state),
                  ),
                  _TaskPillsRow(
                    walkDone: state.walkDone,
                    dietDone: state.dietLogged,
                    moodDone: state.moodLogged,
                    readDone: state.readingDone,
                    onWalkTap: () =>
                        ref.read(homeProvider.notifier).toggleWalk(),
                    onDietTap: () =>
                        ref.read(homeProvider.notifier).toggleDiet(),
                    onMoodTap: () => _showMoodPicker(context),
                    onReadTap: () =>
                        ref.read(homeProvider.notifier).toggleReading(),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.bottomNavHeight + AppSpacing.md,
                    ),
                    child: _QuoteCard(
                      revealStage: _quoteRevealStage,
                      quote: quote.quote,
                      author: quote.author,
                      onTap: () {
                        setState(() {
                          if (_quoteRevealStage < 2) {
                            _quoteRevealStage += 1;
                          } else {
                            _quoteRevealStage = 1;
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showMoodPicker(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mood Check',
                style: AppTextStyles.sessionName.copyWith(fontSize: 26),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Pick how you feel right now.',
                style: AppTextStyles.bodyText.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                children: List.generate(5, (index) {
                  final mood = index + 1;
                  return ChoiceChip(
                    label: Text(
                      '$mood',
                      style: AppTextStyles.buttonText,
                    ),
                    selected: false,
                    onSelected: (_) {
                      ref.read(homeProvider.notifier).setMood(mood);
                      Navigator.of(context).pop();
                    },
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleWorkoutCardTap(
    BuildContext context,
    HomeState state,
  ) async {
    if (state.hasCompletedFirstWorkout) {
      context.push('/home/workout/session');
      return;
    }

    final ready = await _showFirstWorkoutChecklist(context);
    if (!context.mounted || !ready) {
      return;
    }

    context.push('/home/workout/session');
  }

  Future<bool> _showFirstWorkoutChecklist(BuildContext context) async {
    bool hasWater = false;
    bool knowsSession = false;
    bool hasTime = false;

    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final allReady = hasWater && knowsSession && hasTime;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'First Session Check',
                    style: AppTextStyles.sessionName.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Quick prep helps you finish your first workout strong.',
                    style: AppTextStyles.bodyText.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ChecklistTile(
                    label: 'I have water and my essentials',
                    value: hasWater,
                    onChanged: (value) => setModalState(() => hasWater = value),
                  ),
                  _ChecklistTile(
                    label: 'I know today\'s session plan',
                    value: knowsSession,
                    onChanged: (value) =>
                        setModalState(() => knowsSession = value),
                  ),
                  _ChecklistTile(
                    label: 'I have at least 45 minutes',
                    value: hasTime,
                    onChanged: (value) => setModalState(() => hasTime = value),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: allReady
                          ? () => Navigator.of(context).pop(true)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        disabledBackgroundColor: AppColors.elevated,
                        disabledForegroundColor: AppColors.textMuted,
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpacing.md),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        'Start Workout',
                        style: AppTextStyles.buttonText.copyWith(
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        'Skip for now',
                        style: AppTextStyles.labelText.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    return result ?? false;
  }

  Color _sessionColor(String sessionType) {
    final key = sessionType.toLowerCase();
    if (key.contains('upper') || key.contains('push')) {
      return AppColors.upperPush;
    }
    if (key.contains('pull')) {
      return AppColors.upperPull;
    }
    return AppColors.lower;
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.streak,
    required this.freezeCount,
  });

  final int streak;
  final int freezeCount;

  @override
  Widget build(BuildContext context) {
    final count = freezeCount.clamp(0, 7);

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.elevated,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            '🔥',
            style: AppTextStyles.sessionName.copyWith(fontSize: 24),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$streak',
            style: AppTextStyles.sessionName.copyWith(
              fontSize: 32,
              color: AppColors.primary,
            ),
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(count, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index == count - 1 ? 0 : AppSpacing.xs,
                ),
                child: const Icon(
                  Icons.ac_unit_rounded,
                  color: AppColors.freeze,
                  size: 20,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _HeroZone extends StatelessWidget {
  const _HeroZone({
    required this.sessionName,
    required this.displayName,
    this.focusGoal,
  });

  final String sessionName;
  final String displayName;
  final String? focusGoal;

  @override
  Widget build(BuildContext context) {
    final trimmedName = displayName.trim();
    final trimmedGoal = focusGoal?.trim() ?? '';
    final hasName = trimmedName.isNotEmpty;
    final hasGoal = trimmedGoal.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = constraints.maxWidth * 0.60;

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasName)
                Text(
                  'Welcome back, $trimmedName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyText.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              if (hasName) const SizedBox(height: AppSpacing.sm),
              Container(
                width: boxSize,
                height: boxSize,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.elevated,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'BRUX',
                  style: AppTextStyles.sessionName.copyWith(
                    fontSize: 30,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                sessionName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sessionName.copyWith(
                  fontSize: 24,
                  color: AppColors.textMuted,
                ),
              ),
              if (hasGoal) const SizedBox(height: AppSpacing.xs),
              if (hasGoal)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Text(
                    'Focus: $trimmedGoal',
                    style: AppTextStyles.labelText.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({
    required this.sessionLabel,
    required this.sessionName,
    required this.sessionColor,
    required this.onTap,
  });

  final String sessionLabel;
  final String sessionName;
  final Color sessionColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: sessionColor,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sessionLabel.toUpperCase(),
                            style: AppTextStyles.labelText.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.1,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            sessionName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sessionName.copyWith(
                              fontSize: 22,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: Text(
                      '+25 XP',
                      style: AppTextStyles.labelText.copyWith(
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.elevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskPillsRow extends StatelessWidget {
  const _TaskPillsRow({
    required this.walkDone,
    required this.dietDone,
    required this.moodDone,
    required this.readDone,
    required this.onWalkTap,
    required this.onDietTap,
    required this.onMoodTap,
    required this.onReadTap,
  });

  final bool walkDone;
  final bool dietDone;
  final bool moodDone;
  final bool readDone;
  final VoidCallback onWalkTap;
  final VoidCallback onDietTap;
  final VoidCallback onMoodTap;
  final VoidCallback onReadTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          _TaskPill(
            icon: Icons.directions_walk_rounded,
            label: 'Walk',
            xp: '+10',
            isDone: walkDone,
            onTap: onWalkTap,
          ),
          _TaskPill(
            icon: Icons.restaurant_rounded,
            label: 'Diet',
            xp: '+10',
            isDone: dietDone,
            onTap: onDietTap,
          ),
          _TaskPill(
            icon: Icons.mood_rounded,
            label: 'Mood',
            xp: '+5',
            isDone: moodDone,
            onTap: onMoodTap,
          ),
          _TaskPill(
            icon: Icons.menu_book_rounded,
            label: 'Read',
            xp: '+10',
            isDone: readDone,
            onTap: onReadTap,
          ),
        ],
      ),
    );
  }
}

class _TaskPill extends StatelessWidget {
  const _TaskPill({
    required this.icon,
    required this.label,
    required this.xp,
    required this.isDone,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String xp;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textStyle = AppTextStyles.labelText.copyWith(
      color: isDone ? AppColors.complete : AppColors.textPrimary,
      decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
    );

    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDone
                ? AppColors.complete.withValues(alpha: 0.15)
                : AppColors.elevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDone
                  ? AppColors.complete
                  : AppColors.surface.withValues(alpha: 0.80),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDone ? Icons.check_circle_rounded : icon,
                size: 16,
                color: isDone ? AppColors.complete : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(label, style: textStyle),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: Text(
                  xp,
                  style: AppTextStyles.labelText.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.elevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: value ? AppColors.complete : AppColors.surface,
        ),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: (newValue) => onChanged(newValue ?? false),
        activeColor: AppColors.complete,
        checkColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        title: Text(
          label,
          style: AppTextStyles.bodyText.copyWith(
            fontSize: 14,
            color: value ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({
    required this.revealStage,
    required this.quote,
    required this.author,
    required this.onTap,
  });

  final int revealStage;
  final String quote;
  final String author;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.elevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (revealStage == 0)
              Text(
                'Tap to reveal today\'s quote',
                style: AppTextStyles.bodyText.copyWith(
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
              ),
            if (revealStage >= 1)
              Text(
                quote,
                maxLines: revealStage == 1 ? 2 : 5,
                overflow: revealStage == 1
                    ? TextOverflow.ellipsis
                    : TextOverflow.visible,
                style: AppTextStyles.bodyText.copyWith(
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
              ),
            if (revealStage >= 2) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                author,
                style: AppTextStyles.labelText.copyWith(
                  fontSize: 12,
                  color: AppColors.textMuted.withValues(alpha: 0.60),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
