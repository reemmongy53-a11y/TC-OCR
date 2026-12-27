import 'package:material_ui/material_ui.dart';

class LanguageEntity {
  final String code;
  final String nativeName;

  /// الحرف/الحروف اللي بتظهر جوه الدايرة (ع، EN، TR)
  final String badge;
  final bool isRtl;

  const LanguageEntity({
    required this.code,
    required this.nativeName,
    required this.badge,
    required this.isRtl,
  });

  Locale get locale => Locale(code);
}
