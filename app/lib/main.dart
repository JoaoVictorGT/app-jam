import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/onboarding_controller.dart';
import 'l10n/app_localizations.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/favorite_service.dart';
import 'services/interest_service.dart';
import 'services/places_service.dart';
import 'services/storage_service.dart';
import 'views/auth/login_screen.dart';
import 'views/home_shell.dart';
import 'views/onboarding/onboarding_screen.dart';

void main() {
  final storageService = StorageService();
  final apiService = ApiService(storageService);
  final authService = AuthService(apiService, storageService);
  final placesService = PlacesService(apiService);
  final interestService = InterestService(apiService);
  final favoriteService = FavoriteService(apiService);
  final authController = AuthController(authService);

  apiService.onSessionExpired = authController.forceLogout;
  authController.bootstrap();

  runApp(AppJamApp(
    authService: authService,
    placesService: placesService,
    interestService: interestService,
    favoriteService: favoriteService,
    authController: authController,
  ));
}

class AppJamApp extends StatelessWidget {
  const AppJamApp({
    super.key,
    required this.authService,
    required this.placesService,
    required this.interestService,
    required this.favoriteService,
    required this.authController,
  });

  final AuthService authService;
  final PlacesService placesService;
  final InterestService interestService;
  final FavoriteService favoriteService;
  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<PlacesService>.value(value: placesService),
        Provider<InterestService>.value(value: interestService),
        Provider<FavoriteService>.value(value: favoriteService),
        ChangeNotifierProvider<AuthController>.value(value: authController),
        ChangeNotifierProvider<OnboardingController>(
          create: (_) => OnboardingController(authService),
        ),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF6750A4), useMaterial3: true),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        return auth.needsOnboarding ? const OnboardingScreen() : const HomeShell();
    }
  }
}
