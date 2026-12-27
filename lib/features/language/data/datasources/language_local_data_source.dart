import 'package:shared_preferences/shared_preferences.dart';

class LanguageLocalDataSource {
  static const String _key = 'app_language_code';

  final SharedPreferences _prefs;

  LanguageLocalDataSource(this._prefs);

  String? getCode() => _prefs.getString(_key);

  Future<bool> saveCode(String code) => _prefs.setString(_key, code);
}