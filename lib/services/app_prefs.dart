import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  static const _kDark = 'pref_dark';
  static const _kLang = 'pref_lang';

  static Future<bool> getThemeIsDark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDark) ?? false;
  }

  static Future<void> setThemeIsDark(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDark, isDark);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLang) ?? 'en';
  }

  static Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLang, lang);
  }
}
