abstract class LanguageRepository {
  /// null يعني المستخدم لسه ماختارش لغة (أول تشغيل)
  String? getSavedLanguageCode();

  Future<void> saveLanguageCode(String code);
}
