import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:appjam/controllers/auth_controller.dart';
import 'package:appjam/l10n/app_localizations.dart';
import 'package:appjam/services/api_service.dart';
import 'package:appjam/services/auth_service.dart';
import 'package:appjam/services/storage_service.dart';
import 'package:appjam/views/auth/login_screen.dart';

void main() {
  testWidgets('LoginScreen exibe titulo e botao de entrar', (WidgetTester tester) async {
    final storageService = StorageService();
    final apiService = ApiService(storageService);
    final authService = AuthService(apiService, storageService);
    final authController = AuthController(authService);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthController>.value(
        value: authController,
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('pt'));
    // loginTitle e loginButton têm o mesmo texto ("Entrar") propositalmente,
    // então verificamos os campos do formulário para algo inequívoco.
    expect(find.text(l10n.fieldEmailLabel), findsOneWidget);
    expect(find.text(l10n.fieldPasswordLabel), findsOneWidget);
    expect(find.text(l10n.loginButton), findsWidgets);
  });
}
