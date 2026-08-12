import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:appjam/controllers/auth_controller.dart';
import 'package:appjam/controllers/menu_controller.dart';
import 'package:appjam/l10n/app_localizations.dart';
import 'package:appjam/models/instrument_model.dart';
import 'package:appjam/models/user_model.dart';
import 'package:appjam/services/api_service.dart';
import 'package:appjam/services/auth_service.dart';
import 'package:appjam/services/storage_service.dart';
import 'package:appjam/services/user_service.dart';
import 'package:appjam/views/menu/my_data_screen.dart';

void main() {
  testWidgets('MyDataScreen pre-popula o formulario com os dados atuais do usuario',
      (tester) async {
    final storageService = StorageService();
    final apiService = ApiService(storageService);
    final authService = AuthService(apiService, storageService);
    final userService = UserService(apiService);
    final authController = AuthController(authService);
    final menuController = AccountMenuController(userService);

    authController.applyUpdatedUser(const UserModel(
      id: 'user-1',
      email: 'fulano@test.com',
      nickname: 'Fulano',
      playsInBand: true,
      bandName: 'Banda Teste',
      instruments: [UserInstrument(instrument: InstrumentType.guitarra, level: InstrumentLevel.tocoBem)],
    ));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthController>.value(value: authController),
          ChangeNotifierProvider<AccountMenuController>.value(value: menuController),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MyDataScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('pt'));

    expect(find.text(l10n.myDataTitle), findsOneWidget);
    // Instrumento e nivel do usuario ja vem pre-selecionados (chips) a partir do perfil atual.
    expect(find.widgetWithText(ChoiceChip, l10n.instrumentGuitarra), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, l10n.levelTocoBem), findsOneWidget);
    expect(find.text(l10n.myDataDeleteAccount), findsOneWidget);

    final guitarraChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, l10n.instrumentGuitarra),
    );
    expect(guitarraChip.selected, isTrue);

    final tocoBemChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, l10n.levelTocoBem),
    );
    expect(tocoBemChip.selected, isTrue);
  });
}
