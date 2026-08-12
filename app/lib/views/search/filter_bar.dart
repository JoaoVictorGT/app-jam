import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/distance_slider.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.radiusKm,
    required this.onRadiusChanged,
    this.onRadiusChangeEnd,
  });

  final double radiusKm;
  final ValueChanged<double> onRadiusChanged;
  final ValueChanged<double>? onRadiusChangeEnd;

  static const double minKm = 0;
  static const double maxKm = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChoiceChip(
                label: Text(l10n.searchFilterRelevance),
                selected: true,
                onSelected: (_) {},
              ),
              const Spacer(),
              Text(
                l10n.searchDistanceLabel,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.searchDistanceValue(radiusKm.round().toString()),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          DistanceSlider(
            valueKm: radiusKm,
            minKm: minKm,
            maxKm: maxKm,
            onChanged: onRadiusChanged,
            onChangeEnd: onRadiusChangeEnd,
          ),
        ],
      ),
    );
  }
}
