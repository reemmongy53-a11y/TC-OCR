import 'package:shared_preferences/shared_preferences.dart';

class ThemeLocalDataSource {
  static const String _key = 'app_theme_is_dark';

  final SharedPreferences _prefs;

  ThemeLocalDataSource(this._prefs);

  bool getIsDark() => _prefs.getBool(_key) ?? false;

  Future<bool> saveIsDark(bool value) => _prefs.setBool(_key, value);
}