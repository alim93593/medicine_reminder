import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ButtonVariant { filled, outlined, text }

class CustomButton extends StatefulWidget {
  final String label;
  final Future<void> Function()? onPressed;
  final bool isLoading;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final IconData? icon;
  final bool iconOnRight;
  final double? fontSize;
  final FontWeight? fontWeight;
  final ButtonVariant variant;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderRadius,
    this.icon,
    this.iconOnRight = false,
    this.fontSize,
    this.fontWeight,
    this.variant = ButtonVariant.filled,
    this.padding,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _internalLoading = false;

  bool get _isLoading => widget.isLoading || _internalLoading;

  Future<void> _handlePress() async {
    if (_isLoading || widget.onPressed == null) return;
    setState(() => _internalLoading = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _internalLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bgColor = widget.backgroundColor ?? colors.primary;
    final fgColor = widget.foregroundColor ?? colors.onPrimary;
    final size = widget.height ?? 52;
    final radius = widget.borderRadius ?? 12;

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: size,
      child: switch (widget.variant) {
        ButtonVariant.filled => _filledButton(colors, bgColor, fgColor, radius),
        ButtonVariant.outlined => _outlinedButton(
          colors,
          fgColor,
          bgColor,
          radius,
        ),
        ButtonVariant.text => _textButton(colors, fgColor, bgColor),
      },
    );
  }

  Widget _filledButton(AppColors colors, Color bg, Color fg, double radius) {
    return ElevatedButton(
      onPressed: _isLoading ? null : _handlePress,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg.withValues(alpha: 0.4),
        disabledForegroundColor: fg.withValues(alpha: 0.6),
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      child: _buildContent(fg),
    );
  }

  Widget _outlinedButton(AppColors colors, Color fg, Color bg, double radius) {
    return OutlinedButton(
      onPressed: _isLoading ? null : _handlePress,
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        disabledForegroundColor: fg.withValues(alpha: 0.4),
        side: BorderSide(color: widget.borderColor ?? fg, width: 1.5),
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      child: _buildContent(fg),
    );
  }

  Widget _textButton(AppColors colors, Color fg, Color bg) {
    return TextButton(
      onPressed: _isLoading ? null : _handlePress,
      style: TextButton.styleFrom(
        foregroundColor: bg,
        disabledForegroundColor: bg.withValues(alpha: 0.4),
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: _buildContent(bg),
    );
  }

  Widget _buildContent(Color color) {
    final ts = context.textStyles;

    if (_isLoading) {
      return SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
      );
    }

    if (widget.icon == null) {
      return Text(
        widget.label,
        style: ts.medium16.copyWith(
          fontSize: widget.fontSize ?? 16,
          fontWeight: widget.fontWeight ?? FontWeight.w600,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: widget.iconOnRight
          ? [
              Flexible(
                child: Text(
                  widget.label,
                  style: ts.medium16.copyWith(
                    fontSize: widget.fontSize ?? 16,
                    fontWeight: widget.fontWeight ?? FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Icon(widget.icon, size: 20),
            ]
          : [
              Icon(widget.icon, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  style: ts.medium16.copyWith(
                    fontSize: widget.fontSize ?? 16,
                    fontWeight: widget.fontWeight ?? FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
    );
  }
}
