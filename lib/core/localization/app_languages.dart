import 'package:material_ui/material_ui.dart';
import '../../features/language/domain/entities/language_entity.dart';

abstract class AppLanguages {
  static const String defaultCode = 'en';

  static const List<LanguageEntity> supported = [
    LanguageEntity(code: 'ar', nativeName: 'العربية', badge: 'ع', isRtl: true),
    LanguageEntity(code: 'en', nativeName: 'English', badge: 'EN', isRtl: false),
    LanguageEntity(code: 'tr', nativeName: 'Türkçe', badge: 'TR', isRtl: false),
  ];

  static List<Locale> get locales => supported.map((l) => l.locale).toList();

  static Locale get fallbackLocale => const Locale('en');
}