import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nicknameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<AuthController>();
    final success = await controller.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      nickname: _nicknameController.text.trim(),
    );

    if (success) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_messageFor(controller.lastFailure, l10n))),
      );
    }
  }

  String _messageFor(AuthFailure? failure, AppLocalizations l10n) {
    switch (failure) {
      case AuthFailure.emailInUse:
        return l10n.registerEmailInUse;
      case AuthFailure.network:
        return l10n.commonNetworkError;
      case AuthFailure.invalidCredentials:
      case AuthFailure.unknown:
      case null:
        return l10n.commonGenericError;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isSubmitting = context.watch<AuthController>().isSubmitting;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: l10n.fieldNicknameLabel,
                      controller: _nicknameController,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.nickname(v, l10n),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: l10n.fieldEmailLabel,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.email(v, l10n),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: l10n.fieldPasswordLabel,
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) => Validators.password(v, l10n),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: l10n.registerButton,
                      isLoading: isSubmitting,
                      onPressed: () => _submit(l10n),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.registerHaveAccountPrompt),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.registerLoginLink),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
