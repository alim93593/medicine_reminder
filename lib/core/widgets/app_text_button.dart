import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppTextButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final IconData? icon;
  final bool iconOnRight;
  final bool isLoading;

  const AppTextButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.icon,
    this.iconOnRight = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ?? colors.primary,
        disabledForegroundColor: (color ?? colors.primary).withValues(alpha: 0.4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: color ?? colors.primary,
              ),
            )
          : icon == null
              ? Text(
                  label,
                  style: context.textStyles.medium14.copyWith(
                    fontSize: fontSize ?? 14,
                    fontWeight: fontWeight ?? FontWeight.w600,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: iconOnRight
                      ? [
                          Text(
                            label,
                            style: context.textStyles.medium14.copyWith(
                              fontSize: fontSize ?? 14,
                              fontWeight: fontWeight ?? FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(icon, size: 18),
                        ]
                      : [
                          Icon(icon, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            label,
                            style: context.textStyles.medium14.copyWith(
                              fontSize: fontSize ?? 14,
                              fontWeight: fontWeight ?? FontWeight.w600,
                            ),
                          ),
                        ],
                ),
    );
  }
}
