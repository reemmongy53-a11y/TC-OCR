import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';

abstract class AppTheme {
  static ThemeData light(Locale locale) => _build(Brightness.light, locale);
  static ThemeData dark(Locale locale) => _build(Brightness.dark, locale);

  // ألوان الدارك مود (أحمر غامق ورمادي)
  static const Color _darkRedContainer = Color(0xFF3B1118);
  static const Color _darkGrey = Color(0xFF2A2A2C);
  static const Color _darkOutline = Color(0xFF3A3A3C);
  static const Color _darkMutedText = Color(0xFFA1A1A6);

  /// العربي: Cairo، والباقي (إنجليزي/تركي): Inter
  static TextTheme _textTheme(Locale locale, TextTheme base) {
    return locale.languageCode == 'ar'
        ? GoogleFonts.cairoTextTheme(base)
        : GoogleFonts.interTextTheme(base);
  }

  /// كل الأدوار اللونية محددة صراحة، فمفيش أي لون بيتولّد تلقائي (زي الموف)
  static ColorScheme _scheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final base = ColorScheme.fromSeed(
      seedColor: AppColor.red,
      brightness: brightness,
    );

    return base.copyWith(
      primary: AppColor.red,
      onPrimary: AppColor.white,
      primaryContainer: isDark ? _darkRedContainer : AppColor.softPink,
      onPrimaryContainer: isDark ? AppColor.softPink : AppColor.red,
      secondary: AppColor.red,
      onSecondary: AppColor.white,
      secondaryContainer: isDark ? _darkRedContainer : AppColor.softPink,
      onSecondaryContainer: isDark ? AppColor.softPink : AppColor.red,
      tertiary: AppColor.red,
      onTertiary: AppColor.white,
      surface: isDark ? AppColor.black : AppColor.white,
      onSurface: isDark ? AppColor.white : AppColor.black,
      onSurfaceVariant: isDark ? _darkMutedText : const Color(0xFF5E5E5E),
      surfaceContainerHighest: isDark ? _darkGrey : AppColor.grey,
      outlineVariant: isDark ? _darkOutline : AppColor.softGrey,
    );
  }

  static ThemeData _build(Brightness brightness, Locale locale) {
    final isDark = brightness == Brightness.dark;
    final scheme = _scheme(brightness);

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    return base.copyWith(
      textTheme: _textTheme(locale, base.textTheme),
      scaffoldBackgroundColor: isDark ? AppColor.black : AppColor.white,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.primary),
        selectedLabelTextStyle: TextStyle(color: scheme.primary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
    );
  }
}