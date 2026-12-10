import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import 'animated_scale.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    return AnimatedScaleWidget(
          onTap: isEnabled ? onPressed : null,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: isOutlined
                  ? null
                  : LinearGradient(
                      colors: [
                        backgroundColor ?? AppColors.primary,
                        backgroundColor != null
                            ? backgroundColor!.withValues(alpha: 0.8)
                            : const Color(0xFF0F3913),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(14),
              border: isOutlined
                  ? Border.all(color: AppColors.primary, width: 1.5)
                  : null,
            ),
            child: Material(
              color: isOutlined ? Colors.transparent : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: isEnabled ? onPressed : null,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 24,
                  ),
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (icon != null) ...[
                                Icon(
                                  icon,
                                  color: isOutlined
                                      ? AppColors.primary
                                      : Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                              ],
                              Text(
                                label,
                                style: TextStyle(
                                  color: isOutlined
                                      ? AppColors.primary
                                      : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }
}
