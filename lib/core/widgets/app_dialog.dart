import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../localization/locale_keys.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppDialog {
  static Future<void> alert({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmText,
    IconData? icon,
    Color? iconColor,
    Color? iconBgColor,
    bool barrierDismissible = true,
  }) {
    return _show(
      context: context,
      title: title,
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      content: SingleChildScrollView(child: Text(message)),
      barrierDismissible: barrierDismissible,
      actionsBuilder: (ctx) => [
        _actionButton(
          ctx,
          label: confirmText ?? LocaleKeys.ok.tr(),
          onPressed: () => Navigator.pop(ctx),
        ),
      ],
    );
  }

  static Future<bool?> confirm({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    bool isDestructive = false,
    IconData? icon,
    Color? iconColor,
    Color? iconBgColor,
    bool barrierDismissible = true,
  }) {
    return _show<bool>(
      context: context,
      title: title,
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      barrierDismissible: barrierDismissible,
      content: SingleChildScrollView(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: context.textStyles.regular14.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      actionsBuilder: (ctx) => [
        Expanded(
          child: _actionButton(
            ctx,
            label: cancelText ?? LocaleKeys.cancel.tr(),
            onPressed: () => Navigator.pop(ctx, false),
            isOutlined: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            ctx,
            label: confirmText ?? LocaleKeys.confirm.tr(),
            isDestructive: isDestructive,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ),
      ],
    );
  }

  static Future<T?> _show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    required List<Widget> Function(BuildContext) actionsBuilder,
    IconData? icon,
    Color? iconColor,
    Color? iconBgColor,
    bool barrierDismissible = true,
  }) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final defaultIconColor = iconColor ?? colors.primary;
    final defaultIconBg = iconBgColor ?? colors.primary.withValues(alpha: 0.1);

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => Dialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: defaultIconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: defaultIconColor, size: 32),
                ),
                const SizedBox(height: 20),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: textStyles.bold20,
              ),
              const SizedBox(height: 12),
              Flexible(child: content),
              const SizedBox(height: 32),
              Row(children: actionsBuilder(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _actionButton(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    bool isDestructive = false,
    bool isOutlined = false,
  }) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    if (isOutlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: colors.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(
          label,
          style: textStyles.bold14.copyWith(
            color: colors.onSurface,
          ),
        ),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isDestructive ? colors.error : colors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(
        label,
        style: textStyles.bold14.copyWith(
          color: Colors.white,
        ),
      ),
    );
  }
}
