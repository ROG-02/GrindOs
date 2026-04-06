// lib/features/home/widgets/motivational_quote.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class MotivationalQuote extends StatefulWidget {
  const MotivationalQuote({super.key});

  @override
  State<MotivationalQuote> createState() => _MotivationalQuoteState();
}

class _MotivationalQuoteState extends State<MotivationalQuote> {
  late String _quote;
  late String _author;

  static const List<(String, String)> _quotes = [
    ('The only bad workout is the one that didn\'t happen.', 'Unknown'),
    ('Your body can stand almost anything. It\'s your mind you have to convince.', 'Unknown'),
    ('Discipline is choosing between what you want now and what you want most.', 'Abraham Lincoln'),
    ('The pain you feel today will be the strength you feel tomorrow.', 'Arnold Schwarzenegger'),
    ('Success isn\'t always about greatness. It\'s about consistency.', 'Dwayne Johnson'),
    ('The only way to do great work is to love what you do.', 'Steve Jobs'),
    ('Don\'t count the days, make the days count.', 'Muhammad Ali'),
    ('The body achieves what the mind believes.', 'Napoleon Hill'),
    ('Strength does not come from physical capacity. It comes from an indomitable will.', 'Mahatma Gandhi'),
    ('Push yourself, because no one else is going to do it for you.', 'Unknown'),
  ];

  @override
  void initState() {
    super.initState();
    final random = Random();
    final randomQuote = _quotes[random.nextInt(_quotes.length)];
    _quote = randomQuote.$1;
    _author = randomQuote.$2;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLG,
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.format_quote_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              AppSpacing.gapH8,
              Text(
                'DAILY MOTIVATION',
                style: AppTypography.label.copyWith(
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          AppSpacing.gapV12,
          Text(
            '"$_quote"',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontStyle: FontStyle.italic,
              height: 1.6,
            ),
          ),
          AppSpacing.gapV8,
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '— $_author',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
