import 'instrument_model.dart';

enum InterestStatus {
  active,
  cancelled;

  static InterestStatus fromApiValue(String value) {
    return value == 'cancelled' ? InterestStatus.cancelled : InterestStatus.active;
  }
}

class InterestModel {
  const InterestModel({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.date,
    required this.time,
    required this.status,
  });

  final String id;
  final String placeId;
  final String placeName;
  final DateTime date;
  final String time;
  final InterestStatus status;

  factory InterestModel.fromJson(Map<String, dynamic> json) {
    return InterestModel(
      id: json['id'] as String,
      placeId: json['placeId'] as String,
      placeName: json['placeName'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      status: InterestStatus.fromApiValue(json['status'] as String),
    );
  }
}

class ParticipantModel {
  const ParticipantModel({
    required this.userId,
    required this.nickname,
    this.photoUrl,
    required this.playsInBand,
    this.bandName,
    required this.instruments,
  });

  final String userId;
  final String nickname;
  final String? photoUrl;
  final bool playsInBand;
  final String? bandName;
  final List<UserInstrument> instruments;

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      userId: json['userId'] as String,
      nickname: json['nickname'] as String,
      photoUrl: json['photoUrl'] as String?,
      playsInBand: json['playsInBand'] as bool? ?? false,
      bandName: json['bandName'] as String?,
      instruments: (json['instruments'] as List<dynamic>? ?? [])
          .map((e) => UserInstrument.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
