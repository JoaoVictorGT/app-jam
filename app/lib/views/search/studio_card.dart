import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/interest_model.dart';
import '../../models/place_model.dart';

class StudioCard extends StatelessWidget {
  const StudioCard({
    super.key,
    required this.place,
    required this.isFavorite,
    required this.activeInterest,
    required this.onToggleFavorite,
    required this.onMarkInterest,
    required this.onUndoInterest,
  });

  final PlaceModel place;
  final bool isFavorite;
  final InterestModel? activeInterest;
  final VoidCallback onToggleFavorite;
  final VoidCallback onMarkInterest;
  final VoidCallback onUndoInterest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: place.photoUrl != null
                    ? Image.network(
                        place.photoUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const _PlaceholderImage(showSpinner: true);
                        },
                        errorBuilder: (_, _, _) => const _PlaceholderImage(),
                      )
                    : const _PlaceholderImage(),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: _FavoriteButton(
                  isFavorite: isFavorite,
                  onPressed: onToggleFavorite,
                  favoriteLabel: l10n.placeFavoriteTooltip,
                  unfavoriteLabel: l10n.placeUnfavoriteTooltip,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  place.address,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (place.rating != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, size: 18, color: Colors.amber[700]),
                          const SizedBox(width: 2),
                          Text(place.rating!.toStringAsFixed(1)),
                          if (place.userRatingsTotal != null)
                            Text(
                              ' (${place.userRatingsTotal})',
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    if (place.distanceKm != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.place_outlined, size: 18, color: theme.colorScheme.outline),
                          const SizedBox(width: 2),
                          Text('${place.distanceKm!.toStringAsFixed(1)} km'),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _InterestAction(
                  activeInterest: activeInterest,
                  onMarkInterest: onMarkInterest,
                  onUndoInterest: onUndoInterest,
                  l10n: l10n,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestAction extends StatelessWidget {
  const _InterestAction({
    required this.activeInterest,
    required this.onMarkInterest,
    required this.onUndoInterest,
    required this.l10n,
  });

  final InterestModel? activeInterest;
  final VoidCallback onMarkInterest;
  final VoidCallback onUndoInterest;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (activeInterest == null) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: onMarkInterest, child: Text(l10n.placeMarkInterest)),
      );
    }

    return Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(l10n.placeInterestMarkedLabel, style: Theme.of(context).textTheme.bodyMedium),
        ),
        TextButton(onPressed: onUndoInterest, child: Text(l10n.placeUndoInterest)),
      ],
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
    required this.favoriteLabel,
    required this.unfavoriteLabel,
  });

  final bool isFavorite;
  final VoidCallback onPressed;
  final String favoriteLabel;
  final String unfavoriteLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: isFavorite ? unfavoriteLabel : favoriteLabel,
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.redAccent : Colors.white,
        ),
        onPressed: onPressed,
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage({this.showSpinner = false});

  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: showSpinner
            ? const CircularProgressIndicator(strokeWidth: 2)
            : Icon(
                Icons.image_not_supported_outlined,
                color: Theme.of(context).colorScheme.outline,
              ),
      ),
    );
  }
}
