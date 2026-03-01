import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum BadgeColor { blue, green, yellow, red, gray, navy }

class AppBadge extends StatelessWidget {
  final String label;
  final BadgeColor color;

  const AppBadge({
    super.key,
    required this.label,
    this.color = BadgeColor.gray,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  (Color, Color) _colors(BadgeColor c) => switch (c) {
        BadgeColor.blue =>
          (AppColors.blue.withValues(alpha: 0.12), AppColors.blue),
        BadgeColor.green =>
          (AppColors.success.withValues(alpha: 0.12), AppColors.success),
        BadgeColor.yellow =>
          (AppColors.warning.withValues(alpha: 0.15), AppColors.warning),
        BadgeColor.red =>
          (AppColors.error.withValues(alpha: 0.12), AppColors.error),
        BadgeColor.gray =>
          (AppColors.gray100, AppColors.gray600),
        BadgeColor.navy =>
          (AppColors.navy.withValues(alpha: 0.1), AppColors.navy),
      };
}

/// Maps an OrderStatus string to a badge colour.
BadgeColor orderStatusBadgeColor(String status) => switch (status) {
      'pending' => BadgeColor.yellow,
      'preparing' => BadgeColor.blue,
      'ready' => BadgeColor.green,
      'delivering' => BadgeColor.blue,
      'delivered' => BadgeColor.green,
      'paid' => BadgeColor.navy,
      'cancelled' => BadgeColor.red,
      _ => BadgeColor.gray,
    };

/// Maps a TableStatus string to a badge colour.
BadgeColor tableStatusBadgeColor(String status) => switch (status) {
      'available' => BadgeColor.green,
      'occupied' => BadgeColor.red,
      'reserved' => BadgeColor.yellow,
      _ => BadgeColor.gray,
    };
