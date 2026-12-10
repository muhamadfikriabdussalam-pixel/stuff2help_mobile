import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedScaleWidget extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final Duration duration;

  const AnimatedScaleWidget({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.95,
    this.duration = const Duration(milliseconds: 150),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: child.animate(
        effects: [
          ScaleEffect(
            begin: const Offset(1, 1),
            end: Offset(scale, scale),
            duration: duration,
            curve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}
