import 'package:flutter/foundation.dart';

import '../models/instrument_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/api_exception.dart';

class OnboardingController extends ChangeNotifier {
  OnboardingController(this._authService);

  final AuthService _authService;

  final Set<InstrumentType> selectedInstruments = {};
  final Map<InstrumentType, InstrumentLevel> levels = {};
  bool playsInBand = false;
  String bandName = '';
  bool isSubmitting = false;
  bool hasError = false;

  bool get canSubmit =>
      selectedInstruments.isNotEmpty &&
      selectedInstruments.every(levels.containsKey) &&
      (!playsInBand || bandName.trim().isNotEmpty);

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

  Future<UserModel?> submit() async {
    if (!canSubmit) return null;

    isSubmitting = true;
    hasError = false;
    notifyListeners();

    try {
      final user = await _authService.submitOnboarding(
        playsInBand: playsInBand,
        bandName: playsInBand ? bandName.trim() : null,
        instruments: selectedInstruments
            .map((i) => UserInstrument(instrument: i, level: levels[i]!))
            .toList(),
      );
      return user;
    } on ApiException {
      hasError = true;
      return null;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
