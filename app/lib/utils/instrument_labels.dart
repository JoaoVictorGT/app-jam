import '../l10n/app_localizations.dart';
import '../models/instrument_model.dart';

extension InstrumentTypeLabel on InstrumentType {
  String label(AppLocalizations l10n) => switch (this) {
        InstrumentType.vocal => l10n.instrumentVocal,
        InstrumentType.guitarra => l10n.instrumentGuitarra,
        InstrumentType.violao => l10n.instrumentViolao,
        InstrumentType.baixo => l10n.instrumentBaixo,
        InstrumentType.bateria => l10n.instrumentBateria,
        InstrumentType.percussao => l10n.instrumentPercussao,
        InstrumentType.sopro => l10n.instrumentSopro,
        InstrumentType.tecladoPiano => l10n.instrumentTecladoPiano,
        InstrumentType.outro => l10n.instrumentOutro,
      };
}

extension InstrumentLevelLabel on InstrumentLevel {
  String label(AppLocalizations l10n) => switch (this) {
        InstrumentLevel.iniciante => l10n.levelIniciante,
        InstrumentLevel.aprendendo => l10n.levelAprendendo,
        InstrumentLevel.seiMeVirar => l10n.levelSeiMeVirar,
        InstrumentLevel.tocoBem => l10n.levelTocoBem,
        InstrumentLevel.profissional => l10n.levelProfissional,
      };
}
