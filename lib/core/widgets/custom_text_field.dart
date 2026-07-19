import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';
import '../theme/app_text_styles.dart';

class CustomTextField extends HookWidget {
  final String? label;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool readOnly;
  final bool enabled;
  final bool filled;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry? contentPadding;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
    this.enabled = true,
    this.filled = true,
    this.onTap,
    this.focusNode,
    this.contentPadding,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ctrl = controller ?? useTextEditingController();
    final hasInteracted = useState(false);
    final errorText = useState<String?>(null);
    final isPassword = useState(obscureText);
    final focus = focusNode ?? useFocusNode();
    final isFocused = useState(false);

    useEffect(() {
      focus.addListener(() => isFocused.value = focus.hasFocus);
      return;
    }, [focus]);

    final showValidation = hasInteracted.value && !isFocused.value;

    InputBorder buildBorder({required Color color, double width = 1.5}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextFormField(
      controller: ctrl,
      focusNode: focus,
      readOnly: readOnly,
      enabled: enabled,
      obscureText: isPassword.value,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      maxLength: maxLength,
      validator: validator,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onTap: onTap,
      onFieldSubmitted: onSubmitted,
      onChanged: (value) {
        if (!hasInteracted.value) hasInteracted.value = true;
        if (validator != null) errorText.value = validator!(value);
        onChanged?.call(value);
      },
      style: context.textStyles.regular18.copyWith(
        color: enabled
            ? colors.onSurface
            : colors.onSurface.withValues(alpha: 0.5),
      ),
      decoration: InputDecoration(
        hintText: hint ?? label,
        helperText: helperText,
        errorText: hasInteracted.value ? errorText.value : null,
        filled: filled,
        fillColor: enabled
            ? AppPalette.grey100
            : colors.onSurface.withValues(alpha: 0.04),
        prefixIcon: prefixIcon != null
            ? IconTheme(
                data: IconThemeData(color: colors.onSurfaceVariant),
                child: prefixIcon!,
              )
            : null,
        suffixIcon:
            suffixIcon ??
            (obscureText
                ? IconButton(
                    icon: Icon(
                      isPassword.value
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                    onPressed: () => isPassword.value = !isPassword.value,
                  )
                : (validator != null && hasInteracted.value && !isFocused.value
                      ? Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Icon(
                            errorText.value != null
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_rounded,
                            size: 20,
                            color: errorText.value != null
                                ? colors.error
                                : Colors.green,
                          ),
                        )
                      : null)),
        counter: maxLength != null
            ? Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: ctrl,
                  builder: (_, val, _) => Text(
                    '${val.text.length}/$maxLength',
                    style: context.textStyles.regular12.copyWith(
                      color: val.text.length > maxLength!
                          ? colors.error
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : null,
        border: buildBorder(color: colors.outline.withValues(alpha: 0.3)),
        enabledBorder: showValidation
            ? buildBorder(
                color: errorText.value != null ? colors.error : Colors.green,
              )
            : buildBorder(
                color: colors.outline.withValues(alpha: 0.3),
                width: 1,
              ),
        focusedBorder: errorText.value != null
            ? buildBorder(color: colors.error)
            : buildBorder(color: colors.primary),
        errorBorder: buildBorder(color: colors.error),
        focusedErrorBorder: buildBorder(color: colors.error, width: 2),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.outline.withValues(alpha: 0.3)),
        ),
        labelStyle: TextStyle(
          color: isFocused.value ? colors.primary : colors.onSurfaceVariant,
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: colors.onSurfaceVariant.withValues(alpha: 0.5),
          fontSize: 16,
        ),
        helperStyle: TextStyle(
          color: colors.onSurfaceVariant.withValues(alpha: 0.7),
          fontSize: 12,
        ),
        errorStyle: TextStyle(
          color: colors.error,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(
              horizontal: 16,
              vertical: (maxLines ?? 1) > 1 ? 16 : 18,
            ),
      ),
    );
  }
}
