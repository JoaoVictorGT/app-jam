import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/onboarding_controller.dart';
import 'l10n/app_localizations.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'views/auth/login_screen.dart';
import 'views/home_placeholder_screen.dart';
import 'views/onboarding/onboarding_screen.dart';

void main() {
  final storageService = StorageService();
  final apiService = ApiService(storageService);
  final authService = AuthService(apiService, storageService);
  final authController = AuthController(authService);

  apiService.onSessionExpired = authController.forceLogout;
  authController.bootstrap();

  runApp(AppJamApp(authService: authService, authController: authController));
}

class AppJamApp extends StatelessWidget {
  const AppJamApp({super.key, required this.authService, required this.authController});

  final AuthService authService;
  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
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
        return auth.needsOnboarding ? const OnboardingScreen() : const HomePlaceholderScreen();
    }
  }
}
