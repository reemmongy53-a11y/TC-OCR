
abstract class ThemeRepository {
  /// false (فاتح) لو المستخدم لسه ماغيّرش حاجة
  bool getIsDark();

  Future<void> saveIsDark(bool isDark);
}