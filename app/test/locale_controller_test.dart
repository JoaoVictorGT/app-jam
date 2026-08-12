import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:appjam/controllers/locale_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('comeca em null (segue o idioma do sistema) sem preferencia salva', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(prefs);

    expect(controller.locale, isNull);
  });

  test('define e persiste o idioma escolhido', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(prefs);

    await controller.setLocale(const Locale('es'));
    expect(controller.locale, const Locale('es'));
    expect(prefs.getString('appjam_locale'), 'es');
  });

  test('recupera o idioma salvo ao "reiniciar" o app', () async {
    SharedPreferences.setMockInitialValues({'appjam_locale': 'de'});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(prefs);

    expect(controller.locale, const Locale('de'));
  });

  test('volta a seguir o sistema quando definido como null', () async {
    SharedPreferences.setMockInitialValues({'appjam_locale': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(prefs);
    expect(controller.locale, const Locale('en'));

    await controller.setLocale(null);
    expect(controller.locale, isNull);
    expect(prefs.containsKey('appjam_locale'), isFalse);
  });
}
