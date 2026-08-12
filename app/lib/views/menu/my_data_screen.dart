import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/menu_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/instrument_model.dart';
import '../../utils/instrument_labels.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'delete_account_screen.dart';

class MyDataScreen extends StatefulWidget {
  const MyDataScreen({super.key});

  @override
  State<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends State<MyDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _bandNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Adiado para depois do primeiro frame: chamar initEditForm (que notifica
    // listeners) durante initState pode colidir com o build inicial da arvore
    // de Provider quando o controller ainda esta sendo montado.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<AuthController>().currentUser;
      final controller = context.read<AccountMenuController>();
      if (profile != null) {
        controller.initEditForm(profile);
      }
      _nicknameController.text = controller.nickname;
      _bandNameController.text = controller.bandName;
    });
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _bandNameController.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<AccountMenuController>();
    controller.setNickname(_nicknameController.text.trim());
    if (controller.playsInBand) {
      controller.setBandName(_bandNameController.text.trim());
    }

    final updated = await controller.saveProfile();
    if (!mounted) return;

    if (updated != null) {
      context.read<AuthController>().applyUpdatedUser(updated);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.myDataSaveSuccess)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.commonGenericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<AccountMenuController>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myDataTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.fieldNicknameLabel,
                  controller: _nicknameController,
                  validator: (v) => Validators.nickname(v, l10n),
                ),
                const SizedBox(height: 24),
                Text(l10n.onboardingInstrumentsTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: InstrumentType.values.map((instrument) {
                    final selected = controller.selectedInstruments.contains(instrument);
                    return ChoiceChip(
                      label: Text(instrument.label(l10n)),
                      selected: selected,
                      onSelected: (_) => controller.toggleInstrument(instrument),
                    );
                  }).toList(),
                ),
                if (controller.selectedInstruments.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  ...controller.selectedInstruments.map((instrument) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(instrument.label(l10n), style: Theme.of(context).textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: InstrumentLevel.values.map((level) {
                              return ChoiceChip(
                                label: Text(level.label(l10n)),
                                selected: controller.levels[instrument] == level,
                                onSelected: (_) => controller.setLevel(instrument, level),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.onboardingBandQuestion,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Switch(
                      value: controller.playsInBand,
                      onChanged: controller.setPlaysInBand,
                    ),
                  ],
                ),
                if (controller.playsInBand) ...[
                  const SizedBox(height: 8),
                  AppTextField(
                    label: l10n.onboardingBandNameLabel,
                    controller: _bandNameController,
                  ),
                ],
                const SizedBox(height: 32),
                PrimaryButton(
                  label: l10n.commonSave,
                  isLoading: controller.isSavingProfile,
                  onPressed: controller.canSaveProfile ? () => _save(l10n) : null,
                ),
                const SizedBox(height: 24),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    side: BorderSide(color: Theme.of(context).colorScheme.error),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DeleteAccountScreen()),
                  ),
                  child: Text(l10n.myDataDeleteAccount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
