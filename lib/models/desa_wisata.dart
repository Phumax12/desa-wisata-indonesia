class DesaWisata {
  const DesaWisata({
    required this.id,
    required this.name,
    required this.province,
    required this.regency,
    required this.location,
    required this.description,
    required this.attractionTypes,
    required this.attractions,
    required this.cultures,
    required this.activities,
    required this.facilities,
    required this.bestTime,
    required this.howToReach,
    required this.imageAsset,
    this.imageCaption,
    this.imageUrls = const [],
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String province;
  final String regency;
  final String location;
  final String description;
  final List<String> attractionTypes;
  final List<String> attractions;
  final List<String> cultures;
  final List<String> activities;
  final List<String> facilities;
  final String bestTime;
  final String howToReach;
  final String imageAsset;
  final String? imageCaption;
  final List<String> imageUrls;
  final double? latitude;
  final double? longitude;
}
