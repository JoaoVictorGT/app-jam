import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:appjam/controllers/theme_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('usa ThemeMode.system como padrao quando nao ha preferencia salva', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeController(prefs);

    expect(controller.themeMode, ThemeMode.system);
  });

  test('atualiza e persiste o modo escolhido', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeController(prefs);

    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.themeMode, ThemeMode.dark);
    expect(prefs.getString('appjam_theme_mode'), 'dark');

    await controller.setThemeMode(ThemeMode.light);
    expect(controller.themeMode, ThemeMode.light);
    expect(prefs.getString('appjam_theme_mode'), 'light');
  });

  test('recupera o modo salvo ao "reiniciar" o app', () async {
    SharedPreferences.setMockInitialValues({'appjam_theme_mode': 'dark'});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeController(prefs);

    expect(controller.themeMode, ThemeMode.dark);
  });

  test('notifica listeners ao trocar o tema', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeController(prefs);

    var notified = false;
    controller.addListener(() => notified = true);
    await controller.setThemeMode(ThemeMode.dark);

    expect(notified, isTrue);
  });
}
