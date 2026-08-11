import '../l10n/app_localizations.dart';

class Validators {
  Validators._();

  static String? email(String? value, AppLocalizations l10n) {
    final trimmed = value?.trim() ?? '';
    final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    return isValid ? null : l10n.fieldEmailInvalid;
  }

  static String? password(String? value, AppLocalizations l10n) {
    if (value == null || value.length < 8) {
      return l10n.fieldPasswordTooShort;
    }
    return null;
  }

  static String? nickname(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.fieldNicknameRequired;
    }
    return null;
  }
}
