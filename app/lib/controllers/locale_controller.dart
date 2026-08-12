import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController(this._prefs) {
    final stored = _prefs.getString(_prefsKey);
    locale = stored != null ? Locale(stored) : null;
  }

  static const _prefsKey = 'appjam_locale';

  final SharedPreferences _prefs;

  /// `null` significa seguir o idioma do sistema.
  Locale? locale;

  Future<void> setLocale(Locale? newLocale) async {
    if (locale == newLocale) return;
    locale = newLocale;
    notifyListeners();

    if (newLocale == null) {
      await _prefs.remove(_prefsKey);
    } else {
      await _prefs.setString(_prefsKey, newLocale.languageCode);
    }
  }
}
