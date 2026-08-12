import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/interest_controller.dart';
import '../controllers/search_controller.dart' as controllers;
import '../l10n/app_localizations.dart';
import '../services/favorite_service.dart';
import '../services/interest_service.dart';
import '../services/places_service.dart';
import 'interests/my_interests_screen.dart';
import 'search/search_screen.dart';

/// Shell autenticado com navegação por abas (Buscar / Meus Interesses).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<controllers.SearchController>(
          create: (context) => controllers.SearchController(
            context.read<PlacesService>(),
            context.read<InterestService>(),
            context.read<FavoriteService>(),
          ),
        ),
        ChangeNotifierProvider<InterestController>(
          create: (context) => InterestController(context.read<InterestService>()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(_index == 0 ? l10n.navSearch : l10n.navMyInterests),
          actions: [
            IconButton(
              tooltip: l10n.commonLogout,
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<AuthController>().logout(),
            ),
          ],
        ),
        body: IndexedStack(
          index: _index,
          children: const [SearchScreen(), MyInterestsScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.search), label: l10n.navSearch),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border),
              label: l10n.navMyInterests,
            ),
          ],
        ),
      ),
    );
  }
}
