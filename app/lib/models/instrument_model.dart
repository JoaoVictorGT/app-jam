enum InstrumentType {
  vocal,
  guitarra,
  violao,
  baixo,
  bateria,
  percussao,
  sopro,
  tecladoPiano,
  outro;

  String get apiValue => this == InstrumentType.tecladoPiano ? 'teclado_piano' : name;

  static InstrumentType fromApiValue(String value) {
    return InstrumentType.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => InstrumentType.outro,
    );
  }
}

enum InstrumentLevel {
  iniciante,
  aprendendo,
  seiMeVirar,
  tocoBem,
  profissional;

  String get apiValue => switch (this) {
        InstrumentLevel.seiMeVirar => 'sei_me_virar',
        InstrumentLevel.tocoBem => 'toco_bem',
        _ => name,
      };

  static InstrumentLevel fromApiValue(String value) {
    return InstrumentLevel.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => InstrumentLevel.iniciante,
    );
  }
}

class UserInstrument {
  const UserInstrument({required this.instrument, required this.level});

  final InstrumentType instrument;
  final InstrumentLevel level;

  factory UserInstrument.fromJson(Map<String, dynamic> json) {
    return UserInstrument(
      instrument: InstrumentType.fromApiValue(json['instrument'] as String),
      level: InstrumentLevel.fromApiValue(json['level'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'instrument': instrument.apiValue,
        'level': level.apiValue,
      };
}
