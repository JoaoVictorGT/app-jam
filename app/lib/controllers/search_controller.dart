import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/interest_model.dart';
import '../models/place_model.dart';
import '../services/favorite_service.dart';
import '../services/interest_service.dart';
import '../services/places_service.dart';
import '../utils/api_exception.dart';

enum LocationStatus { idle, requesting, granted, denied, deniedForever, serviceDisabled }

enum CancelInterestFailure { tooLate, generic }

class SearchController extends ChangeNotifier {
  SearchController(this._placesService, this._interestService, this._favoriteService);

  final PlacesService _placesService;
  final InterestService _interestService;
  final FavoriteService _favoriteService;

  LocationStatus locationStatus = LocationStatus.idle;
  Position? _currentPosition;

  double radiusKm = 10;
  bool isLoading = false;
  bool isBootstrapping = true;
  bool hasError = false;
  List<PlaceModel> places = [];

  final Set<String> favoritePlaceIds = {};
  final Map<String, String> _favoriteIdByPlaceId = {};
  final Map<String, InterestModel> activeInterestByPlaceId = {};

  Timer? _debounce;

  Future<void> initialize() async {
    isBootstrapping = true;
    notifyListeners();

    await Future.wait([_loadFavorites(), _loadMyInterests()]);
    await _resolveLocationAndSearch();

    isBootstrapping = false;
    notifyListeners();
  }

  Future<void> retryLocation() => _resolveLocationAndSearch();

  Future<void> _resolveLocationAndSearch() async {
    locationStatus = LocationStatus.requesting;
    notifyListeners();

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      locationStatus = LocationStatus.serviceDisabled;
      notifyListeners();
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      locationStatus = LocationStatus.denied;
      notifyListeners();
      return;
    }
    if (permission == LocationPermission.deniedForever) {
      locationStatus = LocationStatus.deniedForever;
      notifyListeners();
      return;
    }

    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
      );
      locationStatus = LocationStatus.granted;
      notifyListeners();
      await search();
    } catch (_) {
      locationStatus = LocationStatus.denied;
      notifyListeners();
    }
  }

  Future<void> search() async {
    final position = _currentPosition;
    if (position == null) return;

    isLoading = true;
    hasError = false;
    notifyListeners();

    try {
      places = await _placesService.search(
        lat: position.latitude,
        lng: position.longitude,
        radiusKm: radiusKm,
      );
    } on ApiException {
      hasError = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateRadiusKm(double km) {
    radiusKm = km;
    notifyListeners();

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), search);
  }

  Future<void> _loadFavorites() async {
    try {
      final favorites = await _favoriteService.fetchMine();
      favoritePlaceIds
        ..clear()
        ..addAll(favorites.map((f) => f.placeId));
      _favoriteIdByPlaceId
        ..clear()
        ..addEntries(favorites.map((f) => MapEntry(f.placeId, f.id)));
    } catch (_) {
      // Favoritos não são essenciais para a tela funcionar; falha silenciosa.
    }
  }

  Future<void> _loadMyInterests() async {
    try {
      final interests = await _interestService.fetchMine();
      activeInterestByPlaceId.clear();
      for (final interest in interests) {
        if (interest.status == InterestStatus.active) {
          activeInterestByPlaceId[interest.placeId] = interest;
        }
      }
    } catch (_) {
      // Idem: não bloqueia a busca de locais.
    }
  }

  bool isFavorite(String placeId) => favoritePlaceIds.contains(placeId);

  Future<void> toggleFavorite(PlaceModel place) async {
    final wasFavorite = isFavorite(place.placeId);

    if (wasFavorite) {
      favoritePlaceIds.remove(place.placeId);
    } else {
      favoritePlaceIds.add(place.placeId);
    }
    notifyListeners();

    try {
      if (wasFavorite) {
        final favoriteId = _favoriteIdByPlaceId[place.placeId];
        if (favoriteId != null) {
          await _favoriteService.remove(favoriteId);
          _favoriteIdByPlaceId.remove(place.placeId);
        }
      } else {
        final favorite = await _favoriteService.create(placeId: place.placeId, placeName: place.name);
        _favoriteIdByPlaceId[place.placeId] = favorite.id;
      }
    } catch (_) {
      if (wasFavorite) {
        favoritePlaceIds.add(place.placeId);
      } else {
        favoritePlaceIds.remove(place.placeId);
      }
      notifyListeners();
    }
  }

  Future<bool> markInterest(PlaceModel place, DateTime date, String time) async {
    try {
      final interest = await _interestService.create(
        placeId: place.placeId,
        placeName: place.name,
        date: date,
        time: time,
      );
      activeInterestByPlaceId[place.placeId] = interest;
      notifyListeners();
      return true;
    } on ApiException {
      return false;
    }
  }

  Future<CancelInterestFailure?> undoInterest(String placeId) async {
    final interest = activeInterestByPlaceId[placeId];
    if (interest == null) return null;

    try {
      await _interestService.cancel(interest.id);
      activeInterestByPlaceId.remove(placeId);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.code == 'INTEREST_CANCELLATION_TOO_LATE'
          ? CancelInterestFailure.tooLate
          : CancelInterestFailure.generic;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
