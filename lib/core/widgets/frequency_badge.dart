import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

enum BadgeVariant { filled, light, outlined }

class FrequencyBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final BadgeVariant variant;
  final double? fontSize;

  const FrequencyBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.variant = BadgeVariant.light,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: switch (variant) {
          BadgeVariant.filled => color,
          BadgeVariant.light => color.withValues(alpha: 0.15),
          BadgeVariant.outlined => Colors.transparent,
        },
        borderRadius: BorderRadius.circular(8),
        border: variant == BadgeVariant.outlined
            ? Border.all(color: color.withValues(alpha: 0.5))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: (fontSize ?? 11) + 2,
              color: variant == BadgeVariant.filled ? Colors.white : color,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.textStyles.bold12.copyWith(
              color: variant == BadgeVariant.filled ? Colors.white : color,
              fontSize: fontSize ?? 11,
            ),
          ),
        ],
      ),
    );
  }
}
