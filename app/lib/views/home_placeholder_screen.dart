import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../l10n/app_localizations.dart';

/// Tela temporária pós-onboarding. Será substituída pela busca de
/// estúdios (Fase 2 - views/search/search_screen.dart).
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthController>().currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (user != null)
              Text(user.nickname, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.read<AuthController>().logout(),
              child: Text(l10n.commonLogout),
            ),
          ],
        ),
      ),
    );
  }
}
