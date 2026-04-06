// lib/features/onboarding/screens/name_screen.dart
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/constants.dart';
import '../../../data/local/app_database.dart';
import '../../../data/local/database_provider.dart';
import '../../../shared/widgets/brux/brux_widget.dart';
import '../models/onboarding_profile.dart';
import '../services/onboarding_profile_service.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/speech_bubble.dart';

class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  final _nameController = TextEditingController();
  final _focusNode = FocusNode();

  BruxState _bruxState = BruxState.idle;
  String _speechText = "Hey! I'm BRUX.\nWhat should I call you?";
  bool _showCelebration = false;
  bool _isSaving = false;

  TrainingGoal? _selectedGoal;
  TrainingExperience? _selectedExperience;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    final name = _nameController.text.trim();
    setState(() {
      if (name.isEmpty) {
        _bruxState = BruxState.idle;
        _speechText = "Hey! I'm BRUX.\nWhat should I call you?";
        _showCelebration = false;
      } else if (name.length < 2) {
        _bruxState = BruxState.idle;
        _speechText = 'Keep typing...';
        _showCelebration = false;
      } else {
        _bruxState = BruxState.dayComplete;
        _speechText = 'Nice to meet you,\n$name! 💪';
        _showCelebration = true;
      }
    });
  }

  bool get _canContinue {
    return _nameController.text.trim().length >= 2 &&
        _selectedGoal != null &&
        _selectedExperience != null &&
        !_isSaving;
  }

  Future<void> _saveAndContinue() async {
    if (!_canContinue) {
      return;
    }

    final name = _nameController.text.trim();
    final goal = _selectedGoal;
    final experience = _selectedExperience;

    if (goal == null || experience == null) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userId = ref.read(currentUserIdProvider);
      final db = ref.read(databaseProvider);

      await db.upsertUser(
        UsersCompanion(
          id: Value(userId),
          displayName: Value(name),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await OnboardingProfileService().saveProfile(
        displayName: name,
        primaryGoal: goal,
        experienceLevel: experience,
      );

      if (!mounted) {
        return;
      }

      context.go('/onboarding/how-it-works');
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your profile. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding/welcome'),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: AppSpacing.screenPadding,
                  child: Column(
                    children: [
                      const Spacer(),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          BruxWidget(
                            state: _bruxState,
                            size: 180,
                            onAnimationComplete: () {
                              if (_bruxState != BruxState.idle) {
                                setState(() => _bruxState = BruxState.idle);
                              }
                            },
                          ),
                          Positioned(
                            top: -20,
                            right: -60,
                            child: SpeechBubble(
                              text: _speechText,
                              showCelebration: _showCelebration,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapV48,
                      _buildProgressDots(),
                      AppSpacing.gapV32,
                      TextField(
                        controller: _nameController,
                        focusNode: _focusNode,
                        textCapitalization: TextCapitalization.words,
                        textAlign: TextAlign.center,
                        style:
                            AppTypography.sessionTitle.copyWith(fontSize: 28),
                        decoration: InputDecoration(
                          hintText: 'Your name',
                          hintStyle: AppTypography.sessionTitle.copyWith(
                            fontSize: 28,
                            color: AppColors.textMuted,
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.borderRadiusLG,
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: AppSpacing.borderRadiusLG,
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                        ),
                      ),
                      AppSpacing.gapV24,
                      _buildSectionTitle('PRIMARY GOAL'),
                      AppSpacing.gapV8,
                      _buildGoalChips(),
                      AppSpacing.gapV16,
                      _buildSectionTitle('TRAINING EXPERIENCE'),
                      AppSpacing.gapV8,
                      _buildExperienceChips(),
                      const Spacer(),
                      PrimaryCtaButton(
                        text: _isSaving ? 'SAVING...' : 'CONTINUE',
                        onPressed: _canContinue ? _saveAndContinue : null,
                      ),
                      AppSpacing.gapV24,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppTypography.label.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildGoalChips() {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: TrainingGoal.values.map((goal) {
        final selected = _selectedGoal == goal;
        return ChoiceChip(
          label: Text(goal.label),
          selected: selected,
          onSelected: (_) {
            setState(() => _selectedGoal = goal);
          },
          labelStyle: AppTypography.bodySmall.copyWith(
            color: selected ? AppColors.background : AppColors.textPrimary,
          ),
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.elevated,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.surface,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusFull,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExperienceChips() {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: TrainingExperience.values.map((experience) {
        final selected = _selectedExperience == experience;
        return ChoiceChip(
          label: Text(experience.label),
          selected: selected,
          onSelected: (_) {
            setState(() => _selectedExperience = experience);
          },
          labelStyle: AppTypography.bodySmall.copyWith(
            color: selected ? AppColors.background : AppColors.textPrimary,
          ),
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.elevated,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.surface,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusFull,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index == 0;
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
    );
  }
}
