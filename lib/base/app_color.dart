import 'package:material_ui/material_ui.dart';

abstract class AppColor {
  // Brand
  static const Color red = Color(0xFFC8102E);
  static const Color redDark = Color(0xFF9E0C24);
  static const Color softPink = Color(0xFFFFEDEB); // خلفية العنصر المختار

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF111111);
  static const Color softGrey = Color(0xFFE5E5E5); // حدود/فواصل
  static const Color grey = Color(0xFFE9E9EC);

  // خلفية الصفحات اللي فيها كروت
  static const Color pageBackground = Color(0xFFF6F6F8);
  static const Color pageBackgroundDark = Color(0xFF0A0A0A);

  // Status
  static const Color success = Color(0xFF15803D);
  static const Color successTint = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningTint = Color(0xFFFEF3C7);
}