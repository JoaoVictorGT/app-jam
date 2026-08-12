import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:appjam/controllers/locale_controller.dart';
import 'package:appjam/controllers/theme_controller.dart';
import 'package:appjam/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MaterialApp aplica o brightness correto conforme o ThemeController muda',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeController(prefs);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: Consumer<ThemeController>(
          builder: (context, ctrl, _) => MaterialApp(
            theme: ThemeData(brightness: Brightness.light),
            darkTheme: ThemeData(brightness: Brightness.dark),
            themeMode: ctrl.themeMode,
            home: Builder(
              builder: (context) => Text(Theme.of(context).brightness.toString()),
            ),
          ),
        ),
      ),
    );

    await controller.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(find.text('Brightness.light'), findsOneWidget);

    await controller.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(find.text('Brightness.dark'), findsOneWidget);

    await controller.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(find.text('Brightness.light'), findsOneWidget);
  });

  testWidgets('MaterialApp troca o idioma renderizado conforme o LocaleController muda',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(prefs);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: Consumer<LocaleController>(
          builder: (context, ctrl, _) => MaterialApp(
            locale: ctrl.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Text(AppLocalizations.of(context).loginTitle),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await controller.setLocale(const Locale('pt'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);

    await controller.setLocale(const Locale('en'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);

    await controller.setLocale(const Locale('es'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);

    await controller.setLocale(const Locale('de'));
    await tester.pumpAndSettle();
    expect(find.text('Anmelden'), findsOneWidget);
  });
}
