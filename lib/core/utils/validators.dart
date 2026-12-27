import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';

abstract class Validators {
  static String? notEmpty(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocaleKeys.errRequired.tr();
    }
    return null;
  }

  static String? email(String? value) {
    final empty = notEmpty(value);
    if (empty != null) return empty;

    final isValid =
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim());
    return isValid ? null : LocaleKeys.errEmailInvalid.tr();
  }

  static String? username(String? value) {
    final empty = notEmpty(value);
    if (empty != null) return empty;

    final isValid = RegExp(r'^[A-Za-z0-9._]{3,}$').hasMatch(value!.trim());
    return isValid ? null : LocaleKeys.errUsernameInvalid.tr();
  }

  /// للتسجيل: 8 أحرف على الأقل
  static String? password(String? value) {
    final empty = notEmpty(value);
    if (empty != null) return empty;

    return value!.length >= 8 ? null : LocaleKeys.errPasswordMin.tr();
  }

  /// لإعادة التعيين: 8 أحرف + رقم + رمز (زي التصميم)
  static String? strongPassword(String? value) {
    final empty = notEmpty(value);
    if (empty != null) return empty;

    final hasLength = value!.length >= 8;
    final hasDigit = RegExp(r'\d').hasMatch(value);
    final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(value);

    return (hasLength && hasDigit && hasSymbol)
        ? null
        : LocaleKeys.errPasswordStrong.tr();
  }

  static String? Function(String?) confirmPassword(
      TextEditingController original,
      ) {
    return (value) {
      final empty = notEmpty(value);
      if (empty != null) return empty;

      return value == original.text ? null : LocaleKeys.errPasswordMismatch.tr();
    };
  }
}
