import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../l10n/app_localizations.dart';
import 'favorites_screen.dart';
import 'my_data_screen.dart';
import 'preferences_screen.dart';
import 'security_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthController>().logout();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthController>().currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuTitle)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage:
                            user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                        child: user?.photoUrl == null
                            ? const Icon(Icons.person, size: 40)
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.nickname ?? '',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(l10n.menuMyData),
                  subtitle: Text(l10n.menuMyDataSubtitle),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyDataScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: Text(l10n.menuFavorites),
                  subtitle: Text(l10n.menuFavoritesSubtitle),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(l10n.menuSecurity),
                  subtitle: Text(l10n.menuSecuritySubtitle),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SecurityScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: Text(l10n.menuPreferences),
                  subtitle: Text(l10n.menuPreferencesSubtitle),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PreferencesScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
                  title: Text(
                    l10n.commonLogout,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(l10n.appTitle, style: Theme.of(context).textTheme.labelLarge),
                Text(
                  l10n.menuFooterDevelopedBy,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
