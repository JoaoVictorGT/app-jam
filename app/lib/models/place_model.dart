class PlaceLocation {
  const PlaceLocation({required this.lat, required this.lng});

  final double lat;
  final double lng;

  factory PlaceLocation.fromJson(Map<String, dynamic> json) {
    return PlaceLocation(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }
}

class PlaceModel {
  const PlaceModel({
    required this.placeId,
    required this.name,
    required this.address,
    this.rating,
    this.userRatingsTotal,
    this.location,
    this.distanceKm,
    this.photoUrl,
  });

  final String placeId;
  final String name;
  final String address;
  final double? rating;
  final int? userRatingsTotal;
  final PlaceLocation? location;
  final double? distanceKm;

  /// URL absoluta (já resolvida com o baseUrl do backend) da foto do local, se houver.
  final String? photoUrl;

  factory PlaceModel.fromJson(Map<String, dynamic> json, {required String Function(String) resolvePhotoUrl}) {
    final rawPhotoUrl = json['photoUrl'] as String?;
    return PlaceModel(
      placeId: json['placeId'] as String,
      name: json['name'] as String,
      address: json['address'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble(),
      userRatingsTotal: json['userRatingsTotal'] as int?,
      location: json['location'] != null
          ? PlaceLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      photoUrl: rawPhotoUrl != null ? resolvePhotoUrl(rawPhotoUrl) : null,
    );
  }
}
