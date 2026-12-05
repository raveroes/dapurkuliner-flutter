class Restaurant {
  final String id;
  final String name;
  final String location;
  final double rating;
  final String openHours;
  final String badge;
  final String highlight;
  final String menuPriceInfo;
  final String category;
  final String distance;
  final String imageUrl;
  final String detailDescription;

  const Restaurant({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.openHours,
    required this.badge,
    required this.highlight,
    required this.menuPriceInfo,
    required this.category,
    required this.distance,
    required this.imageUrl,
    this.detailDescription = '',
  });
}
