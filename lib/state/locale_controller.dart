import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app language (English / Sinhala / Tamil) and remembers it.
class LocaleController extends ChangeNotifier {
  LocaleController._(this._locale);

  static const _key = 'app_language';

  /// code -> name written in its own language (so everyone can find theirs).
  static const languages = <String, String>{
    'en': 'English',
    'si': 'සිංහල',
    'ta': 'தமிழ்',
  };

  Locale _locale;
  Locale get locale => _locale;
  String get code => _locale.languageCode;

  static Future<LocaleController> load() async {
    var code = 'en';
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (saved != null && languages.containsKey(saved)) code = saved;
    } catch (_) {}
    return LocaleController._(Locale(code));
  }

  Future<void> setLanguage(String code) async {
    if (!languages.containsKey(code) || code == _locale.languageCode) return;
    _locale = Locale(code);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, code);
    } catch (_) {}
  }
}
