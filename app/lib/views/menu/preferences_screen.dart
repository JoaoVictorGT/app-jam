import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/locale_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../l10n/app_localizations.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  void _openAppearanceSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeController = context.read<ThemeController>();

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              _AppearanceOption(
                label: l10n.appearanceLight,
                selected: themeController.themeMode == ThemeMode.light,
                onTap: () {
                  themeController.setThemeMode(ThemeMode.light);
                  Navigator.of(sheetContext).pop();
                },
              ),
              _AppearanceOption(
                label: l10n.appearanceDark,
                selected: themeController.themeMode == ThemeMode.dark,
                onTap: () {
                  themeController.setThemeMode(ThemeMode.dark);
                  Navigator.of(sheetContext).pop();
                },
              ),
              _AppearanceOption(
                label: l10n.appearanceSystem,
                selected: themeController.themeMode == ThemeMode.system,
                onTap: () {
                  themeController.setThemeMode(ThemeMode.system);
                  Navigator.of(sheetContext).pop();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _openLanguageSheet(BuildContext context) {
    final localeController = context.read<LocaleController>();

    final options = <(String flag, String label, String code)>[
      ('🇧🇷', AppLocalizations.of(context).languagePtBr, 'pt'),
      ('🇬🇧', AppLocalizations.of(context).languageEnUk, 'en'),
      ('🇪🇸', AppLocalizations.of(context).languageEsEs, 'es'),
      ('🇩🇪', AppLocalizations.of(context).languageDeDe, 'de'),
    ];

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              for (final option in options)
                _LanguageOption(
                  flag: option.$1,
                  label: option.$2,
                  selected: localeController.locale?.languageCode == option.$3,
                  onTap: () {
                    localeController.setLocale(Locale(option.$3));
                    Navigator.of(sheetContext).pop();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.preferencesTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: Text(l10n.preferencesAppearance),
            onTap: () => _openAppearanceSheet(context),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.preferencesLanguage),
            onTap: () => _openLanguageSheet(context),
          ),
        ],
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(label),
      onTap: onTap,
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String flag;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 22)),
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }
}
