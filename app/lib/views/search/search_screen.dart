import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../controllers/search_controller.dart' as controllers;
import '../../l10n/app_localizations.dart';
import '../../models/place_model.dart';
import 'filter_bar.dart';
import 'studio_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<controllers.SearchController>().initialize();
    });
  }

  Future<void> _handleMarkInterest(PlaceModel place) async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: l10n.interestPickerTitle,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null || !mounted) return;

    final formattedTime =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    final controller = context.read<controllers.SearchController>();
    final success = await controller.markInterest(place, date, formattedTime);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.commonGenericError)));
    }
  }

  Future<void> _handleUndoInterest(String placeId) async {
    final l10n = AppLocalizations.of(context);
    final controller = context.read<controllers.SearchController>();
    final failure = await controller.undoInterest(placeId);
    if (failure != null && mounted) {
      final message = failure == controllers.CancelInterestFailure.tooLate
          ? l10n.interestCancellationTooLate
          : l10n.commonGenericError;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<controllers.SearchController>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            FilterBar(
              radiusKm: controller.radiusKm,
              onRadiusChanged: controller.updateRadiusKm,
            ),
            const Divider(height: 1),
            Expanded(child: _buildBody(context, controller)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, controllers.SearchController controller) {
    final l10n = AppLocalizations.of(context);

    if (controller.isBootstrapping) {
      return const Center(child: CircularProgressIndicator());
    }

    switch (controller.locationStatus) {
      case controllers.LocationStatus.serviceDisabled:
        return _LocationMessage(
          icon: Icons.location_off,
          message: l10n.searchLocationServiceDisabled,
          actionLabel: l10n.searchLocationRetry,
          onAction: controller.retryLocation,
        );
      case controllers.LocationStatus.denied:
        return _LocationMessage(
          icon: Icons.location_disabled,
          message: l10n.searchLocationPermissionDenied,
          actionLabel: l10n.searchLocationRetry,
          onAction: controller.retryLocation,
        );
      case controllers.LocationStatus.deniedForever:
        return _LocationMessage(
          icon: Icons.location_disabled,
          message: l10n.searchLocationPermissionDenied,
          actionLabel: l10n.searchLocationRetry,
          onAction: () => Geolocator.openAppSettings(),
        );
      case controllers.LocationStatus.idle:
      case controllers.LocationStatus.requesting:
        return const Center(child: CircularProgressIndicator());
      case controllers.LocationStatus.granted:
        break;
    }

    if (controller.isLoading && controller.places.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.hasError && controller.places.isEmpty) {
      return _LocationMessage(
        icon: Icons.error_outline,
        message: l10n.commonGenericError,
        actionLabel: l10n.searchLocationRetry,
        onAction: controller.search,
      );
    }

    if (controller.places.isEmpty) {
      return Center(child: Text(l10n.searchEmptyResults));
    }

    return RefreshIndicator(
      onRefresh: controller.search,
      child: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.only(bottom: 16, top: 4),
            itemCount: controller.places.length,
            itemBuilder: (context, index) {
              final place = controller.places[index];
              return StudioCard(
                place: place,
                isFavorite: controller.isFavorite(place.placeId),
                activeInterest: controller.activeInterestByPlaceId[place.placeId],
                onToggleFavorite: () => controller.toggleFavorite(place),
                onMarkInterest: () => _handleMarkInterest(place),
                onUndoInterest: () => _handleUndoInterest(place.placeId),
              );
            },
          ),
          if (controller.isLoading)
            const Positioned(top: 0, left: 0, right: 0, child: LinearProgressIndicator()),
        ],
      ),
    );
  }
}

class _LocationMessage extends StatelessWidget {
  const _LocationMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
