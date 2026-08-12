class FavoriteModel {
  const FavoriteModel({
    required this.id,
    required this.placeId,
    required this.placeName,
  });

  final String id;
  final String placeId;
  final String placeName;

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      id: json['id'] as String,
      placeId: json['placeId'] as String,
      placeName: json['placeName'] as String,
    );
  }
}
