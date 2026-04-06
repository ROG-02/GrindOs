// lib/features/onboarding/widgets/animated_tagline.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class AnimatedTagline extends StatefulWidget {
  const AnimatedTagline({super.key, required this.text});

  final String text;

  @override
  State<AnimatedTagline> createState() => _AnimatedTaglineState();
}

class _AnimatedTaglineState extends State<AnimatedTagline>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.text.split(' ');
    
    return Wrap(
      alignment: WrapAlignment.center,
      children: words.asMap().entries.map((entry) {
        final index = entry.key;
        final word = entry.value;
        final delay = index * 0.1;
        
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = (_controller.value - delay).clamp(0.0, 0.3) / 0.3;
            
            return Opacity(
              opacity: progress,
              child: Transform.translate(
                offset: Offset(0, 10 * (1 - progress)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    word,
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
