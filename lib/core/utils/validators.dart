import 'package:easy_localization/easy_localization.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';

class Validators {
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return LocaleKeys.fieldRequired.tr();
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) return LocaleKeys.fieldRequired.tr();
    final regex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return LocaleKeys.invalidEmail.tr();
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return LocaleKeys.fieldRequired.tr();
    if (value.length < 6) return LocaleKeys.passwordTooShort.tr();
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return LocaleKeys.fieldRequired.tr();
    final cleaned = value.replaceAll(RegExp(r'[\s\-().]'), '');
    final regex = RegExp(r'^\+?\d{7,15}$');
    if (!regex.hasMatch(cleaned)) return LocaleKeys.invalidPhone.tr();
    return null;
  }

  static String? minLength(String? value, int min, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.fieldRequired.tr();
    }
    if (value.length < min) {
      return LocaleKeys.passwordTooShort.tr();
    }
    return null;
  }
}
