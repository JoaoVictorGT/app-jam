import 'package:flutter/foundation.dart';

import '../models/instrument_model.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import '../utils/api_exception.dart';

enum PasswordChangeFailure { wrongCurrentPassword, mismatch, tooShort, generic }

class AccountMenuController extends ChangeNotifier {
  AccountMenuController(this._userService);

  final UserService _userService;

  // --- edição de perfil (Meus Dados) ---
  String nickname = '';
  final Set<InstrumentType> selectedInstruments = {};
  final Map<InstrumentType, InstrumentLevel> levels = {};
  bool playsInBand = false;
  String bandName = '';
  bool isSavingProfile = false;

  void initEditForm(UserModel profile) {
    nickname = profile.nickname;
    selectedInstruments
      ..clear()
      ..addAll(profile.instruments.map((i) => i.instrument));
    levels
      ..clear()
      ..addEntries(profile.instruments.map((i) => MapEntry(i.instrument, i.level)));
    playsInBand = profile.playsInBand;
    bandName = profile.bandName ?? '';
    notifyListeners();
  }

  void setNickname(String value) {
    nickname = value;
    notifyListeners();
  }

  void toggleInstrument(InstrumentType instrument) {
    if (selectedInstruments.contains(instrument)) {
      selectedInstruments.remove(instrument);
      levels.remove(instrument);
    } else {
      selectedInstruments.add(instrument);
    }
    notifyListeners();
  }

  void setLevel(InstrumentType instrument, InstrumentLevel level) {
    levels[instrument] = level;
    notifyListeners();
  }

  void setPlaysInBand(bool value) {
    playsInBand = value;
    if (!value) bandName = '';
    notifyListeners();
  }

  void setBandName(String value) {
    bandName = value;
    notifyListeners();
  }

  bool get canSaveProfile =>
      nickname.trim().isNotEmpty &&
      selectedInstruments.isNotEmpty &&
      selectedInstruments.every(levels.containsKey) &&
      (!playsInBand || bandName.trim().isNotEmpty);

  Future<UserModel?> saveProfile() async {
    if (!canSaveProfile) return null;

    isSavingProfile = true;
    notifyListeners();
    try {
      return await _userService.updateProfile(
        nickname: nickname.trim(),
        playsInBand: playsInBand,
        bandName: playsInBand ? bandName.trim() : null,
        instruments: selectedInstruments
            .map((i) => UserInstrument(instrument: i, level: levels[i]!))
            .toList(),
      );
    } on ApiException {
      return null;
    } finally {
      isSavingProfile = false;
      notifyListeners();
    }
  }

  // --- troca de senha (Segurança) ---
  bool isChangingPassword = false;

  Future<PasswordChangeFailure?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (newPassword.length < 8) return PasswordChangeFailure.tooShort;
    if (newPassword != confirmPassword) return PasswordChangeFailure.mismatch;

    isChangingPassword = true;
    notifyListeners();
    try {
      await _userService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return null;
    } on ApiException catch (e) {
      return e.code == 'WRONG_CURRENT_PASSWORD'
          ? PasswordChangeFailure.wrongCurrentPassword
          : PasswordChangeFailure.generic;
    } finally {
      isChangingPassword = false;
      notifyListeners();
    }
  }

  // --- exclusão de conta ---
  bool isDeletingAccount = false;

  Future<bool> deleteAccount() async {
    isDeletingAccount = true;
    notifyListeners();
    try {
      await _userService.deleteAccount();
      return true;
    } on ApiException {
      return false;
    } finally {
      isDeletingAccount = false;
      notifyListeners();
    }
  }
}
