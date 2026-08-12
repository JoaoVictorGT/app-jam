import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/interest_model.dart';
import '../../utils/instrument_labels.dart';

class ParticipantCard extends StatelessWidget {
  const ParticipantCard({super.key, required this.participant});

  final ParticipantModel participant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final instrumentsLabel = participant.instruments
        .map((ui) => '${ui.instrument.label(l10n)} (${ui.level.label(l10n)})')
        .join(' · ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: participant.photoUrl != null
                  ? NetworkImage(participant.photoUrl!)
                  : null,
              child: participant.photoUrl == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(participant.nickname, style: theme.textTheme.titleSmall),
                  if (instrumentsLabel.isNotEmpty)
                    Text(
                      instrumentsLabel,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (participant.playsInBand && (participant.bandName?.isNotEmpty ?? false))
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        l10n.bandLabel(participant.bandName!),
                        style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
