import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TimePickerField extends HookWidget {
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final String? label;
  final String? hintText;
  final String? Function(TimeOfDay?)? validator;
  final bool enabled;

  const TimePickerField({
    super.key,
    this.value,
    required this.onChanged,
    this.label,
    this.hintText,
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
              final picked = await showTimePicker(
                context: context,
                initialTime: value ?? TimeOfDay.now(),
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
            Icons.access_time_rounded,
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
          _formatTime(value, hintText),
          style: context.textStyles.regular16.copyWith(
            color: hasValue ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay? time, String? hint) {
    if (time == null) return hint ?? '';
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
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
        timePickerTheme: TimePickerThemeData(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          hourMinuteTextColor: colors.onSurface,
          hourMinuteColor: colors.surfaceVariant,
          dayPeriodTextColor: colors.onSurface,
          dayPeriodColor: colors.surfaceVariant,
          dialBackgroundColor: colors.surfaceVariant,
          dialHandColor: colors.primary,
          dialTextColor: colors.onSurface,
          entryModeIconColor: colors.primary,
          helpTextStyle: Theme.of(this.context).textTheme.labelLarge?.copyWith(
            color: colors.onSurface,
          ),
          hourMinuteShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          dayPeriodShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      child: child,
    );
  }
}
