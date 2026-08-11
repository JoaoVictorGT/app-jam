import 'instrument_model.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.nickname,
    this.photoUrl,
    required this.playsInBand,
    this.bandName,
    this.instruments = const [],
  });

  final String id;
  final String email;
  final String nickname;
  final String? photoUrl;
  final bool playsInBand;
  final String? bandName;
  final List<UserInstrument> instruments;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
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
