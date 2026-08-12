import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/menu_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<AccountMenuController>();
    final failure = await controller.changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (failure == null) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.securitySuccess)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_messageFor(failure, l10n))),
    );
  }

  String _messageFor(PasswordChangeFailure failure, AppLocalizations l10n) {
    switch (failure) {
      case PasswordChangeFailure.wrongCurrentPassword:
        return l10n.securityErrorWrongCurrent;
      case PasswordChangeFailure.mismatch:
        return l10n.securityErrorMismatch;
      case PasswordChangeFailure.tooShort:
        return l10n.fieldPasswordTooShort;
      case PasswordChangeFailure.generic:
        return l10n.commonGenericError;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isSubmitting = context.watch<AccountMenuController>().isChangingPassword;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.securityCurrentPassword,
                  controller: _currentPasswordController,
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.isEmpty) ? l10n.fieldPasswordTooShort : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l10n.securityNewPassword,
                  controller: _newPasswordController,
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.length < 8) ? l10n.fieldPasswordTooShort : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l10n.securityConfirmPassword,
                  controller: _confirmPasswordController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      v != _newPasswordController.text ? l10n.securityErrorMismatch : null,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l10n.securitySave,
                  isLoading: isSubmitting,
                  onPressed: () => _submit(l10n),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.commonBack),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
