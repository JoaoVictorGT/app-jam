import 'package:flutter/foundation.dart';

import '../models/interest_model.dart';
import '../services/interest_service.dart';
import '../utils/api_exception.dart';
import 'search_controller.dart' show CancelInterestFailure;

export 'search_controller.dart' show CancelInterestFailure;

class InterestSession {
  const InterestSession({required this.interest, required this.participants});

  final InterestModel interest;
  final List<ParticipantModel> participants;
}

class InterestController extends ChangeNotifier {
  InterestController(this._interestService);

  final InterestService _interestService;

  bool isLoading = false;
  bool hasError = false;
  List<InterestSession> sessions = [];

  Future<void> load() async {
    isLoading = true;
    hasError = false;
    notifyListeners();

    try {
      final myInterests = await _interestService.fetchMine();
      final active = myInterests.where((i) => i.status == InterestStatus.active).toList();

      final loadedSessions = <InterestSession>[];
      for (final interest in active) {
        try {
          final participants = await _interestService.fetchParticipants(
            placeId: interest.placeId,
            date: interest.date,
            time: interest.time,
          );
          loadedSessions.add(InterestSession(interest: interest, participants: participants));
        } on ApiException {
          loadedSessions.add(InterestSession(interest: interest, participants: []));
        }
      }
      sessions = loadedSessions;
    } on ApiException {
      hasError = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<CancelInterestFailure?> cancel(InterestModel interest) async {
    try {
      await _interestService.cancel(interest.id);
      sessions = sessions.where((s) => s.interest.id != interest.id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.code == 'INTEREST_CANCELLATION_TOO_LATE'
          ? CancelInterestFailure.tooLate
          : CancelInterestFailure.generic;
    }
  }
}
