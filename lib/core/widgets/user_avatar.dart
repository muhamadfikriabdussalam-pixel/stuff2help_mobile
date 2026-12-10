import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/url_helper.dart';

class UserAvatar extends StatelessWidget {
  final String? fotoUrl;
  final String? name;
  final double radius;
  final Color backgroundColor;
  final Color foregroundColor;

  const UserAvatar({
    super.key,
    this.fotoUrl,
    this.name,
    this.radius = 24,
    this.backgroundColor = Colors.white,
    this.foregroundColor = AppColors.primary,
  });

  String _initial() {
    final trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final resolved = UrlHelper.resolveImageUrl(fotoUrl);

    if (resolved == null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor,
        child: Text(
          _initial(),
          style: TextStyle(
            color: foregroundColor,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.75,
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      child: ClipOval(
        child: Image.network(
          resolved,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Center(
            child: Text(
              _initial(),
              style: TextStyle(
                color: foregroundColor,
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.75,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
