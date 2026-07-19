import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class DatePickerField extends HookWidget {
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? label;
  final String? hintText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? Function(DateTime?)? validator;
  final bool enabled;

  const DatePickerField({
    super.key,
    this.value,
    required this.onChanged,
    this.label,
    this.hintText,
    this.firstDate,
    this.lastDate,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final errorText = useMemoized(
      () => validator?.call(value),
      [value, validator],
    );
    final hasValue = value != null;

    return InkWell(
      onTap: enabled
          ? () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: value ?? DateTime.now(),
                firstDate: firstDate ?? DateTime(1900),
                lastDate: lastDate ?? DateTime(2100),
                builder: (context, child) =>
                    _PickerTheme(context: context, child: child!),
              );
              if (picked != null) onChanged(picked);
            }
          : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          prefixIcon: Icon(
            Icons.calendar_today_rounded,
            color: colors.onSurfaceVariant,
          ),
          suffixIcon: hasValue
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  onPressed: enabled ? () => onChanged(null) : null,
                )
              : null,
          filled: true,
          fillColor: enabled
              ? colors.surface
              : colors.onSurface.withValues(alpha: 0.04),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.error, width: 2),
          ),
        ),
        child: Text(
          _formatDate(value, hintText),
          style: context.textStyles.regular16.copyWith(
            color: hasValue ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date, String? hint) {
    if (date == null) return hint ?? '';
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y/$m/$d';
  }
}

class _PickerTheme extends StatelessWidget {
  final BuildContext context;
  final Widget child;

  const _PickerTheme({required this.context, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = this.context.colors;
    final colorScheme = Theme.of(this.context).colorScheme;
    return Theme(
      data: Theme.of(this.context).copyWith(
        colorScheme: colorScheme.copyWith(
          primary: colors.primary,
          onPrimary: colors.onPrimary,
        ),
        datePickerTheme: DatePickerThemeData(
          headerBackgroundColor: colors.primary,
          headerForegroundColor: colors.onPrimary,
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          dayStyle: Theme.of(this.context).textTheme.bodyMedium,
          todayForegroundColor: WidgetStatePropertyAll(colors.primary),
          todayBackgroundColor: WidgetStatePropertyAll(
            colors.primaryContainer,
          ),
          dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return colors.primary;
            return null;
          }),
          dayForegroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return colors.onPrimary;
            return null;
          }),
          dayOverlayColor: WidgetStatePropertyAll(
            colors.primary.withValues(alpha: 0.12),
          ),
          yearStyle: Theme.of(this.context).textTheme.bodyMedium,
          yearForegroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return colors.onPrimary;
            return colors.onSurface;
          }),
          yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return colors.primary;
            return Colors.transparent;
          }),
          todayBorder: const BorderSide(color: Colors.transparent),
        ),
      ),
      child: child,
    );
  }
}
